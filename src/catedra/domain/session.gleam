import catedra/domain/subject.{type Subject}
import catedra/domain/timer_config.{type TimerConfig}

pub type Phase {
  Focusing
  ShortBreak
  LongBreak
  Paused(resumed_to: PausedFrom)
}

pub type PausedFrom {
  FromFocus
  FromShortBreak
  FromLongBreak
}

pub type SessionOutcome {
  Finished
  Stopped
  Crashed
}

pub type ActiveSession {
  ActiveSession(
    id: String,
    subject: Subject,
    config: TimerConfig,
    phase: Phase,
    current_cycle: Int,
    elapsed_seconds: Int,
    phase_duration_seconds: Int,
    total_focus_seconds: Int,
    started_at: String,
  )
}

pub type CompletedSession {
  CompletedSession(
    id: String,
    subject_id: String,
    cycles_completed: Int,
    total_focus_seconds: Int,
    total_break_seconds: Int,
    started_at: String,
    ended_at: String,
    outcome: SessionOutcome,
  )
}

pub fn phase_duration_seconds(phase: Phase, config: TimerConfig) -> Int {
  case phase {
    Focusing -> config.focus_minutes * 60
    ShortBreak -> config.short_break_minutes * 60
    LongBreak -> config.long_break_minutes * 60
    Paused(FromFocus) -> config.focus_minutes * 60
    Paused(FromShortBreak) -> config.short_break_minutes * 60
    Paused(FromLongBreak) -> config.long_break_minutes * 60
  }
}

pub fn next_phase(current_phase: Phase, current_cycle: Int, config: TimerConfig) -> #(Phase, Int) {
  case current_phase {
    Focusing -> {
      case current_cycle >= config.cycles_before_long {
        True -> #(LongBreak, current_cycle)
        False -> #(ShortBreak, current_cycle)
      }
    }
    ShortBreak -> #(Focusing, current_cycle + 1)
    LongBreak -> #(Focusing, 1)
    Paused(_from) -> #(Focusing, current_cycle)
  }
}
