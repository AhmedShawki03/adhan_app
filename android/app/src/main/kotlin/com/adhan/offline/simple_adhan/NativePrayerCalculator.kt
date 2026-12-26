package com.adhan.offline.simple_adhan

import java.util.Calendar
import kotlin.math.*

object NativePrayerCalculator {
    data class DaySchedule(
        val fajr: Long,
        val dhuhr: Long,
        val asr: Long,
        val maghrib: Long,
        val isha: Long
    )

    fun calculateForDate(
        year: Int,
        month: Int,
        day: Int,
        latitude: Double,
        longitude: Double,
        timezoneOffsetHours: Double,
        methodIndex: Int,
        madhabIndex: Int
    ): DaySchedule {
        val jd = julianDay(year, month, day) - longitude / 360.0
        val (fajrAngle, ishaAngle, ishaMinutes) = methodParams(methodIndex)

        var fajrT = 5.0
        var dhuhrT = 12.0
        var asrT = 15.0
        var sunsetT = 18.0
        var ishaT = 19.0

        val shadowFactor = if (madhabIndex == 1) 2.0 else 1.0

        for (i in 0 until 2) {
            fajrT = sunAngleTime(jd + fajrT / 24.0, latitude, fajrAngle, ccw = true)
            dhuhrT = midDay(jd + dhuhrT / 24.0)
            asrT = asrTime(jd + asrT / 24.0, latitude, shadowFactor)
            sunsetT = sunAngleTime(jd + sunsetT / 24.0, latitude, 0.8333, ccw = false)
            ishaT = if (ishaMinutes != null) {
                sunsetT + ishaMinutes / 60.0
            } else {
                sunAngleTime(jd + ishaT / 24.0, latitude, ishaAngle, ccw = false)
            }
        }

        val offset = timezoneOffsetHours - longitude / 15.0

        fun toMillis(hours: Double): Long {
            val totalMinutes = ((hours + offset) * 60.0).roundToInt()
            return Calendar.getInstance().apply {
                set(year, month - 1, day, 0, 0, 0)
                set(Calendar.MILLISECOND, 0)
                add(Calendar.MINUTE, totalMinutes)
            }.timeInMillis
        }

        return DaySchedule(
            fajr = toMillis(fajrT),
            dhuhr = toMillis(dhuhrT),
            asr = toMillis(asrT),
            maghrib = toMillis(sunsetT),
            isha = toMillis(ishaT)
        )
    }

    private fun methodParams(methodIndex: Int): Triple<Double, Double, Int?> {
        return when (methodIndex) {
            0 -> Triple(19.5, 17.5, null) // Egyptian
            1 -> Triple(18.5, 0.0, 90)    // Umm Al-Qura
            2 -> Triple(18.0, 17.0, null) // MWL
            3 -> Triple(15.0, 15.0, null) // ISNA
            else -> Triple(18.0, 18.0, null) // Karachi
        }
    }

    private fun julianDay(year: Int, month: Int, day: Int): Double {
        var y = year
        var m = month
        if (m <= 2) {
            y -= 1
            m += 12
        }
        val a = floor(y / 100.0)
        val b = 2.0 - a + floor(a / 4.0)
        return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + day + b - 1524.5
    }

    private fun sunPosition(jd: Double): Pair<Double, Double> {
        val d = jd - 2451545.0
        val g = fixAngle(357.529 + 0.98560028 * d)
        val q = fixAngle(280.459 + 0.98564736 * d)
        val l = fixAngle(q + 1.915 * dSin(g) + 0.020 * dSin(2 * g))
        val e = 23.439 - 0.00000036 * d
        val ra = dAtan2(dCos(e) * dSin(l), dCos(l)) / 15.0
        val eqTime = q / 15.0 - fixHour(ra)
        val decl = dAsin(dSin(e) * dSin(l))
        return decl to eqTime
    }

    private fun midDay(jd: Double): Double = fixHour(12.0 - sunPosition(jd).second)

    private fun sunAngleTime(jd: Double, latitude: Double, angle: Double, ccw: Boolean): Double {
        val decl = sunPosition(jd).first
        val noon = midDay(jd)
        val num = -dSin(angle) - dSin(decl) * dSin(latitude)
        val den = dCos(decl) * dCos(latitude)
        val ratio = (num / den).coerceIn(-1.0, 1.0)
        val t = dAcos(ratio) / 15.0
        return noon + if (ccw) -t else t
    }

    private fun asrTime(jd: Double, latitude: Double, shadowFactor: Double): Double {
        val decl = sunPosition(jd).first
        val angle = -dAcot(shadowFactor + dTan(abs(latitude - decl)))
        return sunAngleTime(jd, latitude, angle, ccw = false)
    }

    private fun dSin(d: Double) = sin(d * PI / 180.0)
    private fun dCos(d: Double) = cos(d * PI / 180.0)
    private fun dTan(d: Double) = tan(d * PI / 180.0)
    private fun dAsin(x: Double) = asin(x) * 180.0 / PI
    private fun dAcos(x: Double) = acos(x) * 180.0 / PI
    private fun dAtan2(y: Double, x: Double) = atan2(y, x) * 180.0 / PI
    private fun dAcot(x: Double) = atan(1.0 / x) * 180.0 / PI
    private fun fixAngle(a: Double) = a - 360.0 * floor(a / 360.0)
    private fun fixHour(a: Double) = a - 24.0 * floor(a / 24.0)
}
