/// Configuration for Pomodoro duration intervals
pub type TimerConfig {
  TimerConfig(
    focus_minutes: Int,
    short_break_minutes: Int,
    long_break_minutes: Int,
    cycles_before_long: Int,
  )
}

pub fn default_config() -> TimerConfig {
  TimerConfig(
    focus_minutes: 25,
    short_break_minutes: 5,
    long_break_minutes: 15,
    cycles_before_long: 4,
  )
}
