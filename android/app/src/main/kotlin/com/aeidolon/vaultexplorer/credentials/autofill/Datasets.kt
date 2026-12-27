@file:Suppress("DEPRECATION") // The pre-33 Dataset builder covers every supported release.

package com.aeidolon.vaultexplorer.credentials.autofill

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.os.Build
import android.os.Bundle
import android.service.autofill.Dataset
import android.service.autofill.InlinePresentation
import android.service.autofill.Presentations
import android.view.View
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import android.widget.inline.InlinePresentationSpec
import android.widget.RemoteViews
import androidx.autofill.inline.v1.InlineSuggestionUi
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.credentials.core.Entry
import com.aeidolon.vaultexplorer.credentials.core.FieldKind
import com.aeidolon.vaultexplorer.credentials.core.FormClassifier
import com.aeidolon.vaultexplorer.credentials.core.Item
import com.aeidolon.vaultexplorer.credentials.core.ItemKind
import java.util.Calendar

object Datasets {
    private const val FIELDS = "fields"

    fun put(bundle: Bundle, fields: List<FieldRef>) {
        bundle.putParcelableArrayList(
            FIELDS,
            ArrayList(
                fields.map {
                    Bundle().apply {
                        putParcelable("id", it.id)
                        putString("kind", it.kind.name)
                        putInt("type", it.type)
                        putStringArrayList("options", ArrayList(it.options))
                    }
                },
            ),
        )
    }

    fun fields(bundle: Bundle): List<FieldRef> = bundle.getParcelableArrayList<Bundle>(FIELDS).orEmpty().map {
        it.classLoader = AutofillId::class.java.classLoader
        FieldRef(
            it.getParcelable<AutofillId>("id")!!,
            FieldKind.valueOf(it.getString("kind")!!),
            it.getInt("type"),
            it.getStringArrayList("options").orEmpty(),
        )
    }

    /** Whether [entry] has something to put into a form with [fields]. */
    fun usable(entry: Entry, fields: List<FieldRef>): Boolean {
        val kinds = fields.map { it.kind }
        if (entry.kind !in FormClassifier.itemKinds(kinds)) return false
        val otpOnly = kinds.all { it == FieldKind.OTP }
        return if (otpOnly) entry.hasTotp else true
    }

    /**
     * With [item] null this is a locked placeholder that opens [auth];
     * otherwise it carries the values. Null when there is nothing to fill.
     */
    fun dataset(
        context: Context,
        fields: List<FieldRef>,
        item: Item?,
        title: String,
        subtitle: String,
        auth: IntentSender? = null,
        inlineSpec: InlinePresentationSpec? = null,
    ): Dataset? {
        val views = RemoteViews(context.packageName, R.layout.autofill_item)
        views.setTextViewText(R.id.autofill_title, title)
        views.setTextViewText(R.id.autofill_subtitle, subtitle)
        views.setViewVisibility(R.id.autofill_subtitle, if (subtitle.isEmpty()) View.GONE else View.VISIBLE)
        val inlinePresentation = inlineSpec?.let { inlinePresentation(context, title, subtitle, it) }
        val builder = when {
            inlinePresentation == null -> Dataset.Builder(views)
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> {
                val presentations = Presentations.Builder()
                    .setMenuPresentation(views)
                    .setInlinePresentation(inlinePresentation)
                    .build()
                Dataset.Builder(presentations)
            }
            else -> Dataset.Builder(views).setInlinePresentation(inlinePresentation)
        }
        var any = false
        for (field in fields) {
            val value = item?.let { valueFor(field, it) }
            if (item != null && value == null) continue
            builder.setValue(field.id, value)
            any = true
        }
        if (!any) return null
        if (auth != null) builder.setAuthentication(auth)
        return builder.build()
    }

    private fun inlinePresentation(
        context: Context,
        title: String,
        subtitle: String,
        spec: InlinePresentationSpec,
    ): InlinePresentation {
        val launchIntent = Intent(context, MainActivity::class.java)
        val attribution = PendingIntent.getActivity(
            context,
            INLINE_ATTRIBUTION_REQUEST,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val content = InlineSuggestionUi.newContentBuilder(attribution)
            .setTitle(title)
            .apply { if (subtitle.isNotBlank()) setSubtitle(subtitle) }
            .setContentDescription(if (subtitle.isBlank()) title else "$title, $subtitle")
            .build()
        return InlinePresentation(content.slice, spec, false)
    }

    private fun valueFor(field: FieldRef, item: Item): AutofillValue? {
        if (field.type == View.AUTOFILL_TYPE_DATE) {
            if (item.kind != ItemKind.CARD || field.kind != FieldKind.CARD_EXPIRY) return null
            val (month, year) = FormClassifier.expiry(item) ?: return null
            return AutofillValue.forDate(Calendar.getInstance().apply { clear(); set(year, month - 1, 1) }.timeInMillis)
        }
        val text = FormClassifier.valueFor(field.kind, item, System.currentTimeMillis() / 1000) ?: return null
        if (field.type != View.AUTOFILL_TYPE_LIST) return AutofillValue.forText(text)
        return listIndex(field, text)?.let { AutofillValue.forList(it) }
    }

    /** Matches a month or year against a drop-down's labels. */
    private fun listIndex(field: FieldRef, value: String): Int? {
        val options = field.options
        options.indexOfFirst { it.equals(value, ignoreCase = true) }.takeIf { it >= 0 }?.let { return it }
        val number = value.toIntOrNull() ?: return null
        options.indexOfFirst { option ->
            val digits = option.takeWhile { it.isDigit() }.toIntOrNull()
            digits == number || (field.kind == FieldKind.CARD_EXP_YEAR && digits == number % 100)
        }.takeIf { it >= 0 }?.let { return it }
        if (field.kind == FieldKind.CARD_EXP_MONTH) {
            if (options.size == 12) return number - 1
            if (options.size == 13) return number
        }
        return null
    }

    private const val INLINE_ATTRIBUTION_REQUEST = 721
}
