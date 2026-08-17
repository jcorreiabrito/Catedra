import gleam/json
import gleam/dynamic/decode
import gleam/option.{type Option, Some, None}
import catedra/domain/subject.{type Subject}
import catedra/domain/session.{
  type ActiveSession, type CompletedSession, type Phase,
  Focusing, ShortBreak, LongBreak, Paused,
  FromFocus, FromShortBreak, FromLongBreak,
}
import catedra/data/decoders.{outcome_to_string}

pub fn subject_to_json(subject: Subject) -> json.Json {
  json.object([
    #("id", json.string(subject.id)),
    #("name", json.string(subject.name)),
    #("code", case subject.code {
      Some(c) -> json.string(c)
      None -> json.null()
    }),
    #("color", json.string(subject.color)),
    #("created_at", json.string(subject.created_at)),
  ])
}

pub type CreateSubjectPayload {
  CreateSubjectPayload(
    id: String,
    name: String,
    code: Option(String),
    color: Option(String),
  )
}

pub fn create_subject_decoder() -> decode.Decoder(CreateSubjectPayload) {
  use id <- decode.field("id", decode.string)
  use name <- decode.field("name", decode.string)
  use code <- decode.optional_field("code", None, decode.optional(decode.string))
  use color <- decode.optional_field("color", None, decode.optional(decode.string))
  decode.success(CreateSubjectPayload(id:, name:, code:, color:))
}

pub fn phase_to_string(phase: Phase) -> String {
  case phase {
    Focusing -> "focusing"
    ShortBreak -> "short_break"
    LongBreak -> "long_break"
    Paused(FromFocus) -> "paused_focus"
    Paused(FromShortBreak) -> "paused_short_break"
    Paused(FromLongBreak) -> "paused_long_break"
  }
}

pub fn active_session_to_json(session: ActiveSession) -> json.Json {
  json.object([
    #("id", json.string(session.id)),
    #("subject", subject_to_json(session.subject)),
    #("phase", json.string(phase_to_string(session.phase))),
    #("current_cycle", json.int(session.current_cycle)),
    #("elapsed_seconds", json.int(session.elapsed_seconds)),
    #("phase_duration_seconds", json.int(session.phase_duration_seconds)),
    #("total_focus_seconds", json.int(session.total_focus_seconds)),
    #("started_at", json.string(session.started_at)),
  ])
}

pub fn completed_session_to_json(session: CompletedSession) -> json.Json {
  json.object([
    #("id", json.string(session.id)),
    #("subject_id", json.string(session.subject_id)),
    #("cycles_completed", json.int(session.cycles_completed)),
    #("total_focus_seconds", json.int(session.total_focus_seconds)),
    #("total_break_seconds", json.int(session.total_break_seconds)),
    #("started_at", json.string(session.started_at)),
    #("ended_at", json.string(session.ended_at)),
    #("outcome", json.string(outcome_to_string(session.outcome))),
  ])
}
