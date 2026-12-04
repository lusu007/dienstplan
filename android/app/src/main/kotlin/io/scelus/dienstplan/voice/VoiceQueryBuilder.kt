package io.scelus.dienstplan.voice

internal object VoiceQueryBuilder {
  fun build(
    kind: String,
    subject: String?,
    params: Map<String, Any?> = emptyMap(),
  ): Map<String, Any?> {
    val target = subject?.takeIf { it.isNotBlank() } ?: "self"
    require(target in setOf("self", "partner", "group")) { "Unknown subject" }
    return mapOf("kind" to kind, "subject" to target) + params.filterValues { it != null }
  }
}
