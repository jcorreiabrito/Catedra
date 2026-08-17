import gleeunit
import gleeunit/should
import catedra/domain/timer_config.{default_config}
import catedra/domain/session.{
  CompletedSession, Finished, Focusing, ShortBreak, LongBreak,
  phase_duration_seconds, next_phase,
}
import catedra/domain/stats.{calculate_daily_summary, calculate_total_focus_hours}

pub fn main() {
  gleeunit.main()
}

pub fn phase_transitions_test() {
  let config = default_config()
  
  // Cycle 1-3 focusing should lead to ShortBreak
  let #(phase1, cycle1) = next_phase(Focusing, 1, config)
  phase1 |> should.equal(ShortBreak)
  cycle1 |> should.equal(1)
  
  // ShortBreak should transition back to Focusing and increment cycle
  let #(phase2, cycle2) = next_phase(ShortBreak, 1, config)
  phase2 |> should.equal(Focusing)
  cycle2 |> should.equal(2)
  
  // Cycle 4 focusing should transition to LongBreak
  let #(phase4, cycle4) = next_phase(Focusing, 4, config)
  phase4 |> should.equal(LongBreak)
  cycle4 |> should.equal(4)
}

pub fn timer_durations_test() {
  let config = default_config()
  phase_duration_seconds(Focusing, config) |> should.equal(1500)
  phase_duration_seconds(ShortBreak, config) |> should.equal(300)
  phase_duration_seconds(LongBreak, config) |> should.equal(900)
}

pub fn stats_calculation_test() {
  let sample_sessions = [
    CompletedSession(
      id: "sess-1",
      subject_id: "calc-3",
      cycles_completed: 4,
      total_focus_seconds: 6000,
      total_break_seconds: 1200,
      started_at: "2026-08-17T10:00:00Z",
      ended_at: "2026-08-17T12:00:00Z",
      outcome: Finished,
    ),
    CompletedSession(
      id: "sess-2",
      subject_id: "pds-1",
      cycles_completed: 2,
      total_focus_seconds: 3000,
      total_break_seconds: 600,
      started_at: "2026-08-17T14:00:00Z",
      ended_at: "2026-08-17T15:00:00Z",
      outcome: Finished,
    ),
  ]
  
  let summary = calculate_daily_summary(sample_sessions, "2026-08-17")
  summary.sessions_count |> should.equal(2)
  summary.total_focus_minutes |> should.equal(150)
  summary.completed_cycles |> should.equal(6)
  
  let total_hours = calculate_total_focus_hours(sample_sessions)
  total_hours |> should.equal(2.5)
}
