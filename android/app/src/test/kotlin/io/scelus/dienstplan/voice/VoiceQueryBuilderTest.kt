package io.scelus.dienstplan.voice

import org.junit.Assert.*
import org.junit.Test

class VoiceQueryBuilderTest {
  @Test
  fun omittedSubjectResolvesToSelf() {
    val query = VoiceQueryBuilder.build("nextDuty", null)
    assertEquals("self", query["subject"])
    assertFalse(query.containsKey("date"))
  }

  @Test
  fun calendarDatesRemainDateOnly() {
    val query = VoiceQueryBuilder.build("dutiesOnDate", "partner", mapOf("date" to "2026-09-15"))
    assertEquals("2026-09-15", query["date"])
    assertEquals("partner", query["subject"])
  }

  @Test(expected = IllegalArgumentException::class)
  fun unknownSubjectsAreRejected() {
    VoiceQueryBuilder.build("nextDuty", "everyone")
  }

  @Test
  fun groupIdentifierIsNotLeakedToPartnerQuery() {
    val query = VoiceQueryBuilder.build("nextDuty", "partner", mapOf("groupId" to null))
    assertFalse(query.containsKey("groupId"))
  }
}
