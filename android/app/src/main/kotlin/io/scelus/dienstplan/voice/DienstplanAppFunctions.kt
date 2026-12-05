package io.scelus.dienstplan.voice

import android.os.Build
import androidx.annotation.RequiresApi
import androidx.appfunctions.AppFunctionAppUnknownException
import androidx.appfunctions.AppFunctionDeclaration
import androidx.appfunctions.AppFunctionInvalidArgumentException
import androidx.appfunctions.AppFunctionService
import androidx.appfunctions.AppFunctionServiceEntryPoint
import java.time.LocalDate
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

@RequiresApi(Build.VERSION_CODES.BAKLAVA)
@AppFunctionServiceEntryPoint(
  serviceName = "DienstplanAppFunctionService",
  appFunctionXmlFileName = "dienstplan_app_functions",
)
abstract class DienstplanAppFunctions : AppFunctionService() {
  private val bridge by lazy { VoiceQueryBridge(applicationContext) }

  private suspend fun ask(
    kind: String,
    subject: String? = null,
    params: Map<String, Any?> = emptyMap(),
  ): VoiceResponse =
    withContext(Dispatchers.IO) {
      try {
        VoiceResponse.fromWire(bridge.execute(VoiceQueryBuilder.build(kind, subject, params)))
      } catch (e: CancellationException) {
        throw e
      } catch (e: IllegalArgumentException) {
        throw AppFunctionInvalidArgumentException("Bitte prüfe die Dienstplan-Parameter.")
      } catch (e: VoiceBridgeException) {
        if (e.reason == "invalidRequest")
          throw AppFunctionInvalidArgumentException(
            "Bitte gib ein vollständiges Datum und passende Parameter an."
          )
        throw AppFunctionAppUnknownException("Die Dienstplanabfrage ist derzeit nicht verfügbar.")
      } catch (e: Exception) {
        throw AppFunctionAppUnknownException("Die Dienstplanabfrage ist derzeit nicht verfügbar.")
      }
    }

  /**
   * Find the next planned duty starting tomorrow; report today's duty separately. No clock times
   * exist.
   *
   * @param subject self (default), partner, or group.
   * @param dutyTypeId Optional duty type from listDutyGroupsAndTypes, e.g. N for next night duty.
   * @param groupId Required only for subject group, from listDutyGroupsAndTypes.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun nextDuty(
    subject: String? = null,
    dutyTypeId: String? = null,
    groupId: String? = null,
  ): VoiceResponse =
    ask("nextDuty", subject, mapOf("dutyTypeId" to dutyTypeId, "groupId" to groupId))

  /**
   * Read planned duties on a specific calendar date, including past dates.
   *
   * @param date Complete requested date with year; ask if the year is ambiguous.
   * @param subject self (default), partner, or group.
   * @param groupId Required only for subject group.
   * @param allGroups True to list all working groups from the user's schedule; requires subject
   *   self.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun dutiesOnDate(
    date: LocalDate,
    subject: String? = null,
    groupId: String? = null,
    allGroups: Boolean = false,
  ): VoiceResponse =
    ask(
      "dutiesOnDate",
      subject,
      mapOf("date" to date.toString(), "groupId" to groupId, "allGroups" to allGroups),
    )

  /**
   * Find which duty groups have a duty type on a date. Who means groups, not named people.
   *
   * @param date Complete date; tonight means the night duty on today's plan date, not a currently
   *   running shift.
   * @param dutyTypeId Required known duty type ID; discover IDs with listDutyGroupsAndTypes.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun groupsForShift(date: LocalDate, dutyTypeId: String): VoiceResponse =
    ask("groupsForShift", params = mapOf("date" to date.toString(), "dutyTypeId" to dutyTypeId))

  /**
   * Find the group on the immediately following or preceding shift, not the next occurrence of the
   * same shift.
   *
   * @param direction next or previous; today's duty is the reference, or next duty if today is
   *   free.
   * @param subject self (default), partner, or group.
   * @param groupId Required only for subject group.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun adjacentShift(
    direction: String,
    subject: String? = null,
    groupId: String? = null,
  ): VoiceResponse =
    ask("adjacentShift", subject, mapOf("direction" to direction, "groupId" to groupId))

  /**
   * Find the next free calendar day starting tomorrow; mention today separately if free.
   *
   * @param subject self (default), partner, or group.
   * @param groupId Required only for subject group.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun nextFree(subject: String? = null, groupId: String? = null): VoiceResponse =
    ask("nextFree", subject, mapOf("groupId" to groupId))

  /**
   * Describe the current consecutive free calendar days including today. If working today, describe
   * the next free period. No remaining hours are known.
   *
   * @param subject self (default), partner, or group.
   * @param groupId Required only for subject group.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun freePeriod(subject: String? = null, groupId: String? = null): VoiceResponse =
    ask("freePeriod", subject, mapOf("groupId" to groupId))

  /**
   * Find the next overlap of free calendar days in the user's and configured partner's plans,
   * starting tomorrow. Report today separately.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun commonFree(): VoiceResponse = ask("commonFree")

  /**
   * Summarize duties and free days in a calendar week or weekend.
   *
   * @param period week (Monday-Sunday), weekend (current or upcoming Saturday-Sunday), or
   *   remainingMonth (tomorrow through month end).
   * @param subject self (default), partner, or group.
   * @param groupId Required only for subject group.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun dutiesInPeriod(
    period: String,
    subject: String? = null,
    groupId: String? = null,
  ): VoiceResponse = ask("dutiesInPeriod", subject, mapOf("period" to period, "groupId" to groupId))

  /**
   * Count planned duty days, including training and special duties; excludes free days. Today's
   * duty is separate.
   *
   * @param period remainingMonth for duties still ahead this month; week or weekend also supported.
   * @param subject self (default), partner, or group.
   * @param groupId Required only for subject group.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun countDuties(
    period: String,
    subject: String? = null,
    groupId: String? = null,
  ): VoiceResponse = ask("countDuties", subject, mapOf("period" to period, "groupId" to groupId))

  /**
   * List configured group IDs and duty type IDs needed by the other Dienstplan functions. Does not
   * expose personal appointments or notes.
   */
  @AppFunctionDeclaration(isDescribedByKDoc = true)
  suspend fun listDutyGroupsAndTypes(): VoiceCatalog =
    withContext(Dispatchers.IO) {
      try {
        val catalog = bridge.catalog()
        fun entries(key: String) =
          (catalog[key] as? List<*>)?.map {
            val row = it as Map<*, *>
            VoiceCatalogEntry(row["id"] as String, row["name"] as String)
          } ?: emptyList()
        VoiceCatalog(entries("groups"), entries("dutyTypes"))
      } catch (e: CancellationException) {
        throw e
      } catch (e: Exception) {
        throw AppFunctionAppUnknownException(
          "Die Dienstplan-Konfiguration ist derzeit nicht verfügbar."
        )
      }
    }
}
