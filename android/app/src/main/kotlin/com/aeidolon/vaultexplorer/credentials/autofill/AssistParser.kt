package com.aeidolon.vaultexplorer.credentials.autofill

import android.app.assist.AssistStructure
import android.view.View
import android.view.autofill.AutofillId
import com.aeidolon.vaultexplorer.credentials.core.DomainMatcher
import com.aeidolon.vaultexplorer.credentials.core.FieldKind
import com.aeidolon.vaultexplorer.credentials.core.FieldSignals
import com.aeidolon.vaultexplorer.credentials.core.FormClassifier

/** A field worth filling. [type] is `View.AUTOFILL_TYPE_*`. */
class FieldRef(val id: AutofillId, val kind: FieldKind, val type: Int, val options: List<String>)

class ParsedForm(
    val packageName: String,
    /** Website the fields claim to belong to. Only meaningful from a trusted browser. */
    val webHost: String?,
    val fields: List<FieldRef>,
    val values: List<Pair<FieldKind, String>>,
)

object AssistParser {
    private class Node(
        val id: AutofillId,
        val signals: FieldSignals,
        val type: Int,
        val options: List<String>,
        val value: String,
        val domain: String?,
    )

    fun parse(structure: AssistStructure): ParsedForm {
        val nodes = ArrayList<Node>()
        for (i in 0 until structure.windowNodeCount) {
            walk(structure.getWindowNodeAt(i).rootViewNode, null, nodes, 0)
        }
        val resolved = FormClassifier.resolve(nodes.map { FormClassifier.classify(it.signals) })
        val anchor = resolved.entries.firstOrNull { it.value == FieldKind.PASSWORD }?.key ?: resolved.keys.firstOrNull()
        val domain = anchor?.let { nodes[it].domain }
        // Never spread one site's secrets into another origin's frame.
        val same = resolved.filterKeys { nodes[it].domain == domain }
        return ParsedForm(
            packageName = structure.activityComponent.packageName,
            webHost = domain?.let { DomainMatcher.hostOf(it) },
            fields = same.map { (i, kind) -> FieldRef(nodes[i].id, kind, nodes[i].type, nodes[i].options) },
            values = same.mapNotNull { (i, kind) -> nodes[i].value.takeIf { it.isNotEmpty() }?.let { kind to it } },
        )
    }

    private fun walk(node: AssistStructure.ViewNode, parentDomain: String?, out: MutableList<Node>, depth: Int) {
        if (node.visibility != View.VISIBLE || depth > 80) return
        val domain = node.webDomain?.takeIf { it.isNotEmpty() } ?: parentDomain
        val id = node.autofillId
        val type = node.autofillType
        val html = node.htmlInfo
        val fillable = type == View.AUTOFILL_TYPE_TEXT || type == View.AUTOFILL_TYPE_LIST ||
            type == View.AUTOFILL_TYPE_DATE || html?.tag.equals("input", ignoreCase = true)
        if (id != null && fillable) {
            val value = node.autofillValue
            out.add(
                Node(
                    id = id,
                    signals = FieldSignals(
                        autofillHints = node.autofillHints?.toList().orEmpty(),
                        htmlTag = html?.tag,
                        htmlAttributes = html?.attributes?.associate { it.first.lowercase() to it.second.orEmpty() }.orEmpty(),
                        inputType = node.inputType,
                        hint = node.hint,
                        idEntry = node.idEntry,
                        isTextInput = type != View.AUTOFILL_TYPE_LIST && type != View.AUTOFILL_TYPE_DATE,
                    ),
                    type = if (type == View.AUTOFILL_TYPE_NONE) View.AUTOFILL_TYPE_TEXT else type,
                    options = node.autofillOptions?.map { it.toString() }.orEmpty(),
                    value = if (value != null && value.isText) value.textValue.toString() else "",
                    domain = domain,
                ),
            )
        }
        for (i in 0 until node.childCount) walk(node.getChildAt(i), domain, out, depth + 1)
    }
}
