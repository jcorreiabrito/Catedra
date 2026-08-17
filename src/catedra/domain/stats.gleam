import gleam/list
import gleam/int
import gleam/string
import catedra/domain/session.{type CompletedSession}

pub type DailySummary {
  DailySummary(
    date: String,
    total_focus_minutes: Int,
    sessions_count: Int,
    completed_cycles: Int,
  )
}

pub type StreakStats {
  StreakStats(
    current_streak_days: Int,
    total_focus_hours: Float,
    total_completed_sessions: Int,
  )
}

pub fn calculate_daily_summary(sessions: List(CompletedSession), target_date: String) -> DailySummary {
  let matching = list.filter(sessions, fn(s) { string.starts_with(s.started_at, target_date) })
  
  let total_seconds = list.fold(matching, 0, fn(acc, s) { acc + s.total_focus_seconds })
  let total_cycles = list.fold(matching, 0, fn(acc, s) { acc + s.cycles_completed })
  
  DailySummary(
    date: target_date,
    total_focus_minutes: total_seconds / 60,
    sessions_count: list.length(matching),
    completed_cycles: total_cycles,
  )
}

pub fn calculate_total_focus_hours(sessions: List(CompletedSession)) -> Float {
  let total_seconds = list.fold(sessions, 0, fn(acc, s) { acc + s.total_focus_seconds })
  int.to_float(total_seconds) /. 3600.0
}
