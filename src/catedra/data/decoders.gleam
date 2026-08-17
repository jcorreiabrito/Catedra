import gleam/dynamic/decode
import catedra/domain/subject.{type Subject, Subject}
import catedra/domain/session.{type SessionOutcome, Finished, Stopped, Crashed}

pub fn subject_decoder() -> decode.Decoder(Subject) {
  use id <- decode.field(0, decode.string)
  use name <- decode.field(1, decode.string)
  use code <- decode.field(2, decode.optional(decode.string))
  use color <- decode.field(3, decode.string)
  use created_at <- decode.field(4, decode.string)
  decode.success(Subject(id:, name:, code:, color:, created_at:))
}

pub fn outcome_from_string(raw: String) -> SessionOutcome {
  case raw {
    "finished" -> Finished
    "stopped" -> Stopped
    _ -> Crashed
  }
}

pub fn outcome_to_string(outcome: SessionOutcome) -> String {
  case outcome {
    Finished -> "finished"
    Stopped -> "stopped"
    Crashed -> "crashed"
  }
}
