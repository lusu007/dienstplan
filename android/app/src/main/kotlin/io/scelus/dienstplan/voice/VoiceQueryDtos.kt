package io.scelus.dienstplan.voice

import androidx.appfunctions.AppFunctionSerializable

@AppFunctionSerializable(isDescribedByKDoc = true)
data class VoiceDutyDto(
  /** Calendar date, YYYY-MM-DD. No times are available. */
  val date: String,
  /** Configured duty type identifier. */
  val dutyTypeId: String,
  /** Spoken duty type name. */
  val dutyLabel: String,
  /** Duty group identifier within this schedule. */
  val groupId: String,
  /** Duty group display name, not a person. */
  val groupName: String,
  /** Schedule configuration name. */
  val configName: String,
)

@AppFunctionSerializable(isDescribedByKDoc = true)
data class VoiceResponse(
  /** Read this answer to the user; preserve dates, caveats and today's separate duty. */
  val spokenText: String,
  /**
   * success, notFound, needsSetup, needsPartner, needsClarification, incompleteData,
   * unsupportedSequence or failed.
   */
  val status: String,
  /** Matching planned duties; never actual live staffing or personal appointments. */
  val duties: List<VoiceDutyDto>,
  /** Today's separately reported duties; excluded from next-duty search. */
  val todayDuties: List<VoiceDutyDto>,
  /** First calendar date of the answer period, if applicable. */
  val periodStart: String?,
  /** Last verified date, not necessarily the actual end of an open free period. */
  val periodEnd: String?,
  /** Last searched calendar date. No match beyond this date is implied. */
  val searchedThrough: String?,
  /** Number of duty days or free calendar days, depending on the question. */
  val count: Long?,
  /** True when the free period end is unknown at the verified horizon; not proof it continues. */
  val continuesBeyondHorizon: Boolean,
) {
  companion object {
    internal fun fromWire(wire: Map<String, Any?>): VoiceResponse {
      val answer = wire["answer"] as? Map<*, *> ?: throw VoiceBridgeException("invalidResponse")
      fun duties(key: String) =
        (answer[key] as? List<*>)?.map { item ->
          val d = item as Map<*, *>
          VoiceDutyDto(
            d["date"] as String,
            d["dutyTypeId"] as String,
            d["dutyLabel"] as String,
            d["groupId"] as String,
            d["groupName"] as String,
            d["configName"] as String,
          )
        } ?: emptyList()
      return VoiceResponse(
        wire["spokenText"] as String,
        answer["status"] as String,
        duties("duties"),
        duties("todayDuties"),
        answer["periodStart"] as? String,
        answer["periodEnd"] as? String,
        answer["searchedThrough"] as? String,
        (answer["count"] as? Number)?.toLong(),
        answer["continuesBeyondHorizon"] == true,
      )
    }
  }
}

@AppFunctionSerializable(isDescribedByKDoc = true)
data class VoiceCatalogEntry(
  /** Stable identifier to use in subsequent queries. */
  val id: String,
  /** Display name of the duty group or duty type. */
  val name: String,
)

@AppFunctionSerializable(isDescribedByKDoc = true)
data class VoiceCatalog(
  /** Groups from the user's selected schedule. */
  val groups: List<VoiceCatalogEntry>,
  /** Duty type IDs and names from the user's and partner's selected schedules. */
  val dutyTypes: List<VoiceCatalogEntry>,
)
