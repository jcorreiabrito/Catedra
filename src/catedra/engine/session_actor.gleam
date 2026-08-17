import gleam/erlang/process.{type Subject, type Timer}
import gleam/otp/actor
import gleam/option.{type Option, Some, None}
import catedra/domain/session.{
  type ActiveSession, type CompletedSession,
  ActiveSession, CompletedSession, Focusing, ShortBreak, LongBreak, Paused,
  FromFocus, FromShortBreak, FromLongBreak, Stopped,
  phase_duration_seconds, next_phase,
}
import catedra/domain/subject.{type Subject as DomainSubject}
import catedra/domain/timer_config.{type TimerConfig}

pub type Msg {
  Tick
  Pause
  Resume
  Stop(reply: Subject(CompletedSession))
  GetState(reply: Subject(ActiveSession))
}

pub type State {
  State(
    session: ActiveSession,
    timer: Option(Timer),
    self_subject: Subject(Msg),
    on_complete: fn(CompletedSession) -> Nil,
  )
}

pub fn start(
  id: String,
  subject: DomainSubject,
  config: TimerConfig,
  started_at: String,
  on_complete: fn(CompletedSession) -> Nil,
) -> Result(actor.Started(Subject(Msg)), actor.StartError) {
  let initial_state = State(
    session: ActiveSession(
      id: id,
      subject: subject,
      config: config,
      phase: Focusing,
      current_cycle: 1,
      elapsed_seconds: 0,
      phase_duration_seconds: config.focus_minutes * 60,
      total_focus_seconds: 0,
      started_at: started_at,
    ),
    timer: None,
    self_subject: process.new_subject(),
    on_complete: on_complete,
  )
  
  actor.new(initial_state)
  |> actor.on_message(handle_message)
  |> actor.start()
}

fn handle_message(state: State, msg: Msg) -> actor.Next(State, Msg) {
  case msg {
    Tick -> handle_tick(state)
    
    Pause -> {
      case state.timer {
        Some(t) -> {
          let _ = process.cancel_timer(t)
          Nil
        }
        None -> Nil
      }
      let paused_phase = case state.session.phase {
        Focusing -> Paused(FromFocus)
        ShortBreak -> Paused(FromShortBreak)
        LongBreak -> Paused(FromLongBreak)
        p -> p
      }
      let updated_session = ActiveSession(..state.session, phase: paused_phase)
      actor.continue(State(..state, session: updated_session, timer: None))
    }
    
    Resume -> {
      let restored_phase = case state.session.phase {
        Paused(FromFocus) -> Focusing
        Paused(FromShortBreak) -> ShortBreak
        Paused(FromLongBreak) -> LongBreak
        p -> p
      }
      let new_timer = process.send_after(state.self_subject, 1000, Tick)
      let updated_session = ActiveSession(..state.session, phase: restored_phase)
      actor.continue(State(..state, session: updated_session, timer: Some(new_timer)))
    }
    
    Stop(reply) -> {
      case state.timer {
        Some(t) -> {
          let _ = process.cancel_timer(t)
          Nil
        }
        None -> Nil
      }
      let completed = CompletedSession(
        id: state.session.id,
        subject_id: state.session.subject.id,
        cycles_completed: state.session.current_cycle,
        total_focus_seconds: state.session.total_focus_seconds,
        total_break_seconds: 0,
        started_at: state.session.started_at,
        ended_at: state.session.started_at,
        outcome: Stopped,
      )
      process.send(reply, completed)
      state.on_complete(completed)
      actor.stop()
    }
    
    GetState(reply) -> {
      process.send(reply, state.session)
      actor.continue(state)
    }
  }
}

fn handle_tick(state: State) -> actor.Next(State, Msg) {
  let session = state.session
  let new_elapsed = session.elapsed_seconds + 1
  let new_total_focus = case session.phase {
    Focusing -> session.total_focus_seconds + 1
    _ -> session.total_focus_seconds
  }
  
  case new_elapsed >= session.phase_duration_seconds {
    True -> {
      let #(next_p, next_c) = next_phase(session.phase, session.current_cycle, session.config)
      let next_dur = phase_duration_seconds(next_p, session.config)
      let updated_session = ActiveSession(
        ..session,
        phase: next_p,
        current_cycle: next_c,
        elapsed_seconds: 0,
        phase_duration_seconds: next_dur,
        total_focus_seconds: new_total_focus,
      )
      let timer = process.send_after(state.self_subject, 1000, Tick)
      actor.continue(State(..state, session: updated_session, timer: Some(timer)))
    }
    False -> {
      let updated_session = ActiveSession(
        ..session,
        elapsed_seconds: new_elapsed,
        total_focus_seconds: new_total_focus,
      )
      let timer = process.send_after(state.self_subject, 1000, Tick)
      actor.continue(State(..state, session: updated_session, timer: Some(timer)))
    }
  }
}
