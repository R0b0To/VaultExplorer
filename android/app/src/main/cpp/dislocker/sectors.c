/* -*- coding: utf-8 -*- */
/* -*- mode: c -*- */
/*
 * Dislocker -- enables to read/write on BitLocker encrypted partitions under
 * Linux
 * Copyright (C) 2012-2013  Romain Coltel, Hervé Schauer Consultants
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License
 * as published by the Free Software Foundation; either version 2
 * of the License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301,
 * USA.
 */

#define _GNU_SOURCE 1

#include <unistd.h>
#include <errno.h>

#include "dislocker/common.h"
#include "dislocker/return_values.h"
#include "dislocker/encryption/decrypt.h"
#include "dislocker/encryption/encrypt.h"
#include "dislocker/encryption/encommon.priv.h"
#include "dislocker/metadata/metadata.h"
#include "dislocker/inouts/inouts.priv.h"
#ifdef VE_DISLOCKER_XTS_ENGINE
#include "dis_accel.h"
#endif


/* Struct passed to range workers for contiguous buffer enc/decryption */
typedef struct _range_arg
{
	uint16_t sector_size;
	off_t    sector_start;
	int      use_xts_batch;

	uint8_t* input;
	uint8_t* output;

	dis_iodata_t* io_data;
} range_arg_t;



/** Prototype of functions used internally */
static void decrypt_range(size_t begin, size_t end, void* params);
static void encrypt_range(size_t begin, size_t end, void* params);
static void flush_xts_run(
	dis_iodata_t* io_data,
	int encrypt,
	off_t sector_start,
	uint16_t sector_size,
	uint8_t* input,
	uint8_t* output,
	size_t run_start,
	size_t run_end
);
static void fix_read_sector_seven(
	dis_iodata_t* io_data,
	off_t sector_address,
	uint8_t *input,
	uint8_t *output
);
static void fix_read_sector_vista(
	dis_iodata_t* io_data,
	uint8_t* input,
	uint8_t *output
);
static void fix_write_sector_vista(
	dis_iodata_t* io_data,
	uint8_t* input,
	uint8_t *output
);




/**
 * Read and decrypt one or more sectors
 * @warning The sector_start has to be correctly aligned
 *
 * @param io_data The data structure containing volume's information
 * @param nb_read_sector The number of sectors to read
 * @param sector_size The size of one sector
 * @param sector_start The offset of the first sector to read; See the warning
 * above
 * @param output The output buffer where to put decrypted data
 * @return TRUE if result can be trusted, FALSE otherwise
 */
int read_decrypt_sectors(
	dis_iodata_t* io_data,
	size_t nb_read_sector,
	uint16_t sector_size,
	off_t sector_start,
	uint8_t* output)
{
	// Check parameters
	if(!io_data || !output)
		return FALSE;
	if(nb_read_sector == 0 || sector_size == 0)
		return TRUE;


	size_t   nb_loop = 0;
	size_t   size    = nb_read_sector * sector_size;
	uint8_t* input   = dis_malloc(size);
	off_t    off     = sector_start + io_data->part_off;

	/* Read the sectors we need */
	ssize_t read_size = dis_pread(io_data->volume_fd, input, size, off);

	if(read_size <= 0)
	{
		memset(output, 0, size);
		dis_free(input);
		dis_printf(
			L_ERROR,
			"Unable to read %#" F_SIZE_T " bytes from %#" F_OFF_T "\n",
			size,
			off
		);
		return FALSE;
	}


	/*
	 * We are assuming that we always have a "sector size" multiple disk length
	 * Can this assumption be wrong? I don't think so :)
	 */
	nb_loop = (size_t) read_size / sector_size;
	if(nb_loop < nb_read_sector)
		memset(output + nb_loop * sector_size, 0, (nb_read_sector - nb_loop) * sector_size);

	range_arg_t arg;
	arg.sector_size   = sector_size;
	arg.sector_start  = sector_start;
	arg.input         = input;
	arg.output        = output;
	arg.io_data       = io_data;
#ifdef VE_DISLOCKER_XTS_ENGINE
	arg.use_xts_batch = (io_data->crypt &&
	                     io_data->crypt->ctx.ve_xts_key != NULL &&
	                     io_data->crypt->decrypt_fn == decrypt_xts);
	{
		const size_t min_bytes = arg.use_xts_batch ? (512u * 1024u) : (64u * 1024u);
		size_t min_per_chunk = min_bytes / sector_size;
		if(min_per_chunk == 0) min_per_chunk = 1;
		ve_dis_parallel_for(nb_loop, min_per_chunk, decrypt_range, &arg);
	}
#else
	arg.use_xts_batch = 0;
	decrypt_range(0, nb_loop, &arg);
#endif

	dis_free(input);

	return TRUE;
}


/**
 * Encrypt and write one or more sectors
 * @warning The sector_start has to be correctly aligned
 *
 * @param io_data The data structure containing volume's information
 * @param nb_write_sector The number of sectors to write
 * @param sector_size The size of one sector
 * @param sector_start The offset of the first sector to write; See the warning
 * above
 * @param output The input buffer which has to be encrypted and written
 * @return TRUE if result can be trusted, FALSE otherwise
 */
int encrypt_write_sectors(
	dis_iodata_t* io_data,
	size_t nb_write_sector,
	uint16_t sector_size,
	off_t sector_start,
	uint8_t* input)
{
	// Check parameter
	if(!io_data || !input)
		return FALSE;
	if(nb_write_sector == 0 || sector_size == 0)
		return TRUE;

	const size_t size = nb_write_sector * sector_size;
	uint8_t* output = dis_malloc(size);

	range_arg_t arg;
	arg.sector_size   = sector_size;
	arg.sector_start  = sector_start;
	arg.input         = input;
	arg.output        = output;
	arg.io_data       = io_data;
#ifdef VE_DISLOCKER_XTS_ENGINE
	arg.use_xts_batch = (io_data->crypt &&
	                     io_data->crypt->ctx.ve_xts_key != NULL &&
	                     io_data->crypt->encrypt_fn == encrypt_xts);
	{
		const size_t min_bytes = arg.use_xts_batch ? (512u * 1024u) : (64u * 1024u);
		size_t min_per_chunk = min_bytes / sector_size;
		if(min_per_chunk == 0) min_per_chunk = 1;
		ve_dis_parallel_for(nb_write_sector, min_per_chunk, encrypt_range, &arg);
	}
#else
	arg.use_xts_batch = 0;
	encrypt_range(0, nb_write_sector, &arg);
#endif

	/* Write the sectors we want */
	ssize_t write_size = dis_pwrite(
		io_data->volume_fd,
		output,
		size,
		sector_start + io_data->part_off
	);

	dis_free(output);
	if(write_size <= 0)
		return FALSE;

	return TRUE;
}


static void flush_xts_run(
	dis_iodata_t* io_data,
	int encrypt,
	off_t sector_start,
	uint16_t sector_size,
	uint8_t* input,
	uint8_t* output,
	size_t run_start,
	size_t run_end)
{
	if(run_end <= run_start)
		return;
	const size_t n = run_end - run_start;
	off_t run_offset = sector_start + (off_t)run_start * sector_size;
	uint8_t* run_in  = input + run_start * sector_size;
	uint8_t* run_out = output + run_start * sector_size;
#ifdef VE_DISLOCKER_XTS_ENGINE
	if(run_offset >= 0 &&
	   ve_dis_xts_crypt_range(io_data->crypt->ctx.ve_xts_key, encrypt,
	                          (uint64_t)run_offset / sector_size, n, sector_size,
	                          run_in, run_out))
		return;
#endif
	size_t i;
	for(i = 0; i < n; ++i)
	{
		off_t off = run_offset + (off_t)i * sector_size;
		int ok = encrypt
			? encrypt_sector(io_data->crypt, run_in + i * sector_size, off, run_out + i * sector_size)
			: decrypt_sector(io_data->crypt, run_in + i * sector_size, off, run_out + i * sector_size);
		if(!ok)
			dis_printf(L_CRITICAL, "%s of sector %#" F_OFF_T " failed!\n",
			           encrypt ? "Encryption" : "Decryption", off);
	}
}


/**
 * Decrypt a contiguous sector range [begin, end)
 */
static void decrypt_range(size_t begin, size_t end, void* params)
{
	if(!params || begin >= end)
		return;

	range_arg_t* args     = (range_arg_t*)params;
	dis_iodata_t* io_data = args->io_data;

	int      hover        = 0;
	uint16_t version      = dis_metadata_information_version(io_data->metadata);
	uint16_t sector_size  = args->sector_size;
	uint64_t encrypted_volume_total_sectors = io_data->encrypted_volume_size / sector_size;

	off_t    offset       = args->sector_start + (off_t)begin * sector_size;
	uint8_t* loop_input   = args->input + begin * sector_size;
	uint8_t* loop_output  = args->output + begin * sector_size;
	size_t   run_start    = end; /* end == no active XTS run */

	size_t loop;
	for(loop = begin; loop < end;
	    ++loop,
	    offset      += sector_size,
	    loop_input  += sector_size,
	    loop_output += sector_size)
	{
		off_t sector_offset = args->sector_start / sector_size + (off_t)loop;

		/* Check for zero out areas */
		hover = dis_metadata_is_overwritten(
			io_data->metadata,
			offset,
			sector_size);
		if(hover == DIS_RET_ERROR_METADATA_FILE_OVERWRITE)
		{
			if(run_start < end)
			{
				flush_xts_run(io_data, 0, args->sector_start, sector_size, args->input, args->output, run_start, loop);
				run_start = end;
			}
			memset(loop_output, 0, sector_size);
			continue;
		}


		/* Check for sectors fixing and non-encrypted sectors */
		if(version == V_SEVEN &&
		   (uint64_t)sector_offset < io_data->nb_backup_sectors)
		{
			if(run_start < end)
			{
				flush_xts_run(io_data, 0, args->sector_start, sector_size, args->input, args->output, run_start, loop);
				run_start = end;
			}
			fix_read_sector_seven(io_data, offset, loop_input, loop_output);
		}
		else if(version == V_SEVEN &&
		       (uint64_t)offset >= io_data->encrypted_volume_size)
		{
			if(run_start < end)
			{
				flush_xts_run(io_data, 0, args->sector_start, sector_size, args->input, args->output, run_start, loop);
				run_start = end;
			}
			dis_printf(L_DEBUG,
				"  > Copying sector from 0x%" F_OFF_T
				" (%" F_SIZE_T " bytes)\n",
				offset, sector_size
			);
			memcpy(loop_output, loop_input, sector_size);
		}
		else if(version == V_VISTA && (sector_offset < 16 || sector_offset + 1 == (off_t)encrypted_volume_total_sectors))
		{
			if(run_start < end)
			{
				flush_xts_run(io_data, 0, args->sector_start, sector_size, args->input, args->output, run_start, loop);
				run_start = end;
			}
			if(sector_offset < 1 || sector_offset + 1 == (off_t)encrypted_volume_total_sectors)
				fix_read_sector_vista(io_data, loop_input, loop_output);
			else
			{
				dis_printf(L_DEBUG,
					"  > Copying sector from 0x%" F_OFF_T
					" (%" F_SIZE_T " bytes)\n",
					offset, sector_size
				);
				memcpy(loop_output, loop_input, sector_size);
			}
		}
		else if(args->use_xts_batch)
		{
			if(run_start == end) run_start = loop;
		}
		else
		{
			if(!decrypt_sector(io_data->crypt, loop_input, offset, loop_output))
				dis_printf(L_CRITICAL, "Decryption of sector %#" F_OFF_T " failed!\n", offset);
		}
	}

	if(run_start < end)
		flush_xts_run(io_data, 0, args->sector_start, sector_size, args->input, args->output, run_start, end);
}


/**
 * Encrypt a contiguous sector range [begin, end)
 */
static void encrypt_range(size_t begin, size_t end, void* params)
{
	if(!params || begin >= end)
		return;

	range_arg_t* args     = (range_arg_t*)params;
	dis_iodata_t* io_data = args->io_data;

	uint16_t version      = dis_metadata_information_version(io_data->metadata);
	uint16_t sector_size  = args->sector_size;
	uint64_t encrypted_volume_total_sectors = io_data->encrypted_volume_size / sector_size;

	off_t    offset       = args->sector_start + (off_t)begin * sector_size;
	uint8_t* loop_input   = args->input + begin * sector_size;
	uint8_t* loop_output  = args->output + begin * sector_size;
	size_t   run_start    = end; /* end == no active XTS run */

	size_t loop;
	for(loop = begin; loop < end;
	    ++loop,
	    offset      += sector_size,
	    loop_input  += sector_size,
	    loop_output += sector_size)
	{
		off_t sector_offset = args->sector_start / sector_size + (off_t)loop;

		if(version == V_VISTA && (sector_offset < 16 || sector_offset + 1 == (off_t)encrypted_volume_total_sectors))
		{
			if(run_start < end)
			{
				flush_xts_run(io_data, 1, args->sector_start, sector_size, args->input, args->output, run_start, loop);
				run_start = end;
			}
			if(sector_offset < 1 || sector_offset + 1 == (off_t)encrypted_volume_total_sectors)
				fix_write_sector_vista(io_data, loop_input, loop_output);
			else
				memcpy(loop_output, loop_input, sector_size);
		}
		else if(version == V_SEVEN &&
		       (uint64_t)offset >= io_data->encrypted_volume_size)
		{
			if(run_start < end)
			{
				flush_xts_run(io_data, 1, args->sector_start, sector_size, args->input, args->output, run_start, loop);
				run_start = end;
			}
			memcpy(loop_output, loop_input, sector_size);
		}
		else if(args->use_xts_batch)
		{
			if(run_start == end) run_start = loop;
		}
		else
		{
			if(!encrypt_sector(io_data->crypt, loop_input, offset, loop_output))
				dis_printf(L_CRITICAL, "Encryption of sector %#" F_OFF_T " failed!\n", offset);
		}
	}

	if(run_start < end)
		flush_xts_run(io_data, 1, args->sector_start, sector_size, args->input, args->output, run_start, end);
}






/**
 * "Fix" the firsts sectors of a BitLocker volume encrypted with W$ Seven for
 * read operation
 *
 * @param io_data Data needed by the decryption to deal with encrypted data
 * @param sector_address Address of the sector to decrypt
 * @param output The buffer where to put fixed data
 */
static void fix_read_sector_seven(
	dis_iodata_t* io_data,
	off_t sector_address,
	uint8_t* input,
	uint8_t* output)
{
	// Check parameter
	if(!output)
		return;

	ssize_t read_size;

	/*
	 * NTFS's boot sectors are saved into the field "boot_sectors_backup" into
	 * metadata's header: the information structure. This field should have been
	 * reported into the "backup_sectors_addr" field of the dis_iodata_t
	 * structure.
	 * So we can use them here to give a good NTFS partition's beginning.
	 */
	off_t from = sector_address;
	off_t to   = from + (off_t)io_data->backup_sectors_addr;

	dis_printf(L_DEBUG, "  Fixing sector (7): from %#" F_OFF_T " to %#" F_OFF_T
	                 "\n", from, to);

	to += io_data->part_off;

	/* Read the real sector we need, at the offset we need it */
	read_size = dis_pread(io_data->volume_fd, input, io_data->sector_size, to);

	if(read_size <= 0)
	{
		memset(output, 0, io_data->sector_size);
		dis_printf(
			L_ERROR,
			"Unable to read %#" F_SIZE_T " bytes from %#" F_OFF_T "\n",
			io_data->sector_size,
			to
		);
		return;
	}

	to -= io_data->part_off;

	/* If the sector wasn't yet encrypted, don't decrypt it */
	if((uint64_t)to >= io_data->encrypted_volume_size)
	{
		memcpy(output, input, io_data->sector_size);
	}
	else
	{
		decrypt_sector(
			io_data->crypt,
			input,
			to,
			output
		);
	}
}


/**
 * "Fix" the firsts sectors of a BitLocker volume encrypted with W$ Vista for
 * read operation
 *
 * @param io_data Data needed by the decryption to deal with encrypted data
 * @param input The sector which needs a fix
 * @param output The buffer where to put fixed data
 */
static void fix_read_sector_vista(dis_iodata_t* io_data,
                                  uint8_t* input, uint8_t* output)
{
	// Check parameter
	if(!input || !output)
		return;

	/*
	 * Only two fields need to be changed: the NTFS signature and the MFT mirror
	 */
	memcpy(output, input, io_data->sector_size);

	dis_metadata_vista_vbr_fve2ntfs(io_data->metadata, output);
}


/**
 * "Fix" the firsts sectors of a BitLocker volume encrypted with W$ Vista for
 * write operation
 *
 * @param io_data Data needed by the decryption to deal with encrypted data
 * @param input The sector which needs a fix
 * @param output The buffer where to put fixed data
 */
static void fix_write_sector_vista(dis_iodata_t* io_data,
                                   uint8_t* input, uint8_t* output)
{
	// Check parameter
	if(!input || !output)
		return;

	/*
	 * Only two fields need to be changed: the NTFS signature and the MFT mirror
	 */
	memcpy(output, input, io_data->sector_size);

	dis_metadata_vista_vbr_ntfs2fve(io_data->metadata, output);
}
