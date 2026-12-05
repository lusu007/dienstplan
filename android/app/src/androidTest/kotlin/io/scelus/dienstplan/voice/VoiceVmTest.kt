package io.scelus.dienstplan.voice

import android.content.ContentValues
import android.content.Intent
import android.database.sqlite.SQLiteDatabase
import android.os.Build
import android.os.SystemClock
import androidx.appfunctions.AppFunctionData
import androidx.appfunctions.AppFunctionManager
import androidx.appfunctions.ExecuteAppFunctionRequest
import androidx.appfunctions.ExecuteAppFunctionResponse
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import java.time.LocalDate
import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.runBlocking
import org.junit.Assert.*
import org.junit.Assume.assumeTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

/** Real-engine tests. Fixture writes are deliberately restricted to a development emulator. */
@RunWith(AndroidJUnit4::class)
class VoiceVmTest {
  private val context
    get() = InstrumentationRegistry.getInstrumentation().targetContext

  private val ownConfig = "Einsatz- und Streifendienst"
  private val partnerConfig = "Polizeirevier Lehe/Geestemünde"

  private fun database(): SQLiteDatabase =
    SQLiteDatabase.openDatabase(
      context.getDatabasePath("dienstplan.db").path,
      null,
      SQLiteDatabase.OPEN_READWRITE,
    )

  private fun initializeAppDatabase() {
    val file = context.getDatabasePath("dienstplan.db")
    if (file.exists()) return
    val instrumentation = InstrumentationRegistry.getInstrumentation()
    val activity =
      instrumentation.startActivitySync(
        Intent()
          .setClassName(context.packageName, "io.scelus.dienstplan.MainActivity")
          .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
      )
    try {
      val deadline = SystemClock.elapsedRealtime() + 15_000
      while (SystemClock.elapsedRealtime() < deadline) {
        if (file.exists()) {
          val ready = runCatching { database().use { it.version > 0 } }.getOrDefault(false)
          if (ready) return
        }
        SystemClock.sleep(100)
      }
      error("The app did not initialize its database")
    } finally {
      instrumentation.runOnMainSync { activity.finish() }
      instrumentation.waitForIdleSync()
    }
  }

  @Before
  fun configureEmulatorFixture() {
    assumeTrue("Fixture writes require the dev app", context.packageName.endsWith(".dev"))
    assumeTrue("Fixture writes require an emulator", Build.HARDWARE in setOf("ranchu", "goldfish"))
    initializeAppDatabase()
    database().use { db ->
      db.beginTransaction()
      try {
        db.delete("settings", null, null)
        db.insertOrThrow(
          "settings",
          null,
          ContentValues().apply {
            put("language", "de")
            put("active_config_name", ownConfig)
            put("my_duty_group", "Dienstgruppe 1")
            put("partner_config_name", partnerConfig)
            put("partner_duty_group", "Dienstgruppe 2")
            put("created_at", System.currentTimeMillis())
            put("updated_at", System.currentTimeMillis())
          },
        )
        db.setTransactionSuccessful()
      } finally {
        db.endTransaction()
      }
    }
  }

  private suspend fun ask(kind: String, parameters: Map<String, Any?> = emptyMap()): Map<*, *> {
    val wire = VoiceQueryBridge(context).execute(mapOf("kind" to kind) + parameters)
    assertTrue("Missing request correlation", (wire["requestId"] as? String)?.isNotBlank() == true)
    assertTrue("Missing spoken answer", (wire["spokenText"] as? String)?.isNotBlank() == true)
    assertFalse("Clock times must not be invented", (wire["spokenText"] as String).contains(" Uhr"))
    return wire["answer"] as Map<*, *>
  }

  @Test
  fun closedAppNextDutyAndPartnerUseSeparatePlans() = runBlocking {
    // Instrumentation starts the application without a calendar Activity.
    val own = ask("nextDuty")
    assertEquals("success", own["status"])
    val duty = (own["duties"] as List<*>).single() as Map<*, *>
    assertEquals(ownConfig, duty["configName"])
    assertTrue(LocalDate.parse(duty["date"] as String).isAfter(LocalDate.now()))
    val partner = ask("nextDuty", mapOf("subject" to "partner"))
    assertEquals("success", partner["status"])
    assertEquals(
      partnerConfig,
      ((partner["duties"] as List<*>).single() as Map<*, *>)["configName"],
    )
  }

  @Test
  fun allApprovedQueryKindsRunThroughTheNativeBridge() = runBlocking {
    val today = LocalDate.now()
    val queries =
      listOf(
        "nextDuty" to emptyMap(),
        "nextDuty" to mapOf("subject" to "partner"),
        "dutiesOnDate" to mapOf("date" to today.plusDays(2).toString()),
        "groupsForShift" to mapOf("date" to today.toString(), "dutyTypeId" to "N"),
        "adjacentShift" to mapOf("direction" to "next"),
        "groupsForShift" to mapOf("date" to today.minusDays(3).toString(), "dutyTypeId" to "S"),
        "nextFree" to emptyMap(),
        "freePeriod" to emptyMap(),
        "commonFree" to emptyMap(),
        "dutiesInPeriod" to mapOf("period" to "weekend"),
        "dutiesInPeriod" to mapOf("period" to "week"),
        "nextDuty" to mapOf("dutyTypeId" to "N"),
        "countDuties" to mapOf("period" to "remainingMonth"),
        "adjacentShift" to mapOf("direction" to "previous"),
        "nextDuty" to mapOf("subject" to "group", "groupId" to "DG2", "dutyTypeId" to "N"),
        "dutiesOnDate" to mapOf("date" to today.plusDays(1).toString(), "allGroups" to true),
      )
    for ((kind, parameters) in queries) {
      val answer = ask(kind, parameters)
      assertTrue(
        "Unexpected result for $kind: $answer",
        answer["status"] in setOf("success", "notFound", "unsupportedSequence"),
      )
    }
  }

  @Test
  fun concurrentEnginesReturnTheirOwnRequestAndPlan() = runBlocking {
    coroutineScope {
      val first = async { VoiceQueryBridge(context).execute(mapOf("kind" to "nextDuty")) }
      val second = async {
        VoiceQueryBridge(context).execute(mapOf("kind" to "nextDuty", "subject" to "partner"))
      }
      val own = first.await()
      val partner = second.await()
      assertNotEquals(own["requestId"], partner["requestId"])
      assertEquals("success", (own["answer"] as Map<*, *>)["status"])
      assertEquals("success", (partner["answer"] as Map<*, *>)["status"])
    }
  }

  @Test
  fun nativeCatalogFindsConfiguredGroupsAndTypes() = runBlocking {
    val catalog = VoiceQueryBridge(context).catalog()
    assertEquals(5, (catalog["groups"] as List<*>).size)
    assertTrue((catalog["dutyTypes"] as List<*>).any { (it as Map<*, *>)["id"] == "N" })
  }

  @Test
  fun missingSetupAndPartnerAreExplicit() = runBlocking {
    database().use { it.delete("settings", null, null) }
    assertEquals("needsSetup", ask("nextDuty")["status"])
    configureEmulatorFixture()
    database().use {
      it.update(
        "settings",
        ContentValues().apply {
          putNull("partner_config_name")
          putNull("partner_duty_group")
        },
        null,
        null,
      )
    }
    assertEquals("needsPartner", ask("nextDuty", mapOf("subject" to "partner"))["status"])
  }

  @Test
  fun androidPlatformRecognizesTheDeclaredFunction() = runBlocking {
    val manager = AppFunctionManager.getInstance(context)
    assertNotNull("Android AppFunctions are unavailable on this system image", manager)
    assertTrue(
      manager!!.isAppFunctionEnabled(
        context.packageName,
        "io.scelus.dienstplan.voice.DienstplanAppFunctions#nextDuty",
      )
    )
  }

  @Test
  fun androidPlatformInvokesTheGeneratedService() = runBlocking {
    val manager = AppFunctionManager.getInstance(context)
    assertNotNull("Android AppFunctions are unavailable on this system image", manager)
    val response =
      manager!!.executeAppFunction(
        ExecuteAppFunctionRequest(
          context.packageName,
          "io.scelus.dienstplan.voice.DienstplanAppFunctions#nextDuty",
          AppFunctionData.EMPTY,
        )
      )
    assertTrue("System dispatch failed: $response", response is ExecuteAppFunctionResponse.Success)
    val result =
      checkNotNull(
          (response as ExecuteAppFunctionResponse.Success)
            .returnValue
            .getAppFunctionData(ExecuteAppFunctionResponse.Success.PROPERTY_RETURN_VALUE)
        )
        .deserialize(VoiceResponse::class.java)
    assertEquals("success", result.status)
    assertEquals(ownConfig, result.duties.single().configName)
    assertTrue(result.spokenText.isNotBlank())
  }
}
