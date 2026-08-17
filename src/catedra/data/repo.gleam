import gleam/option.{Some, None}
import gleam/dynamic/decode
import sqlight
import catedra/domain/subject.{type Subject}
import catedra/domain/session.{type CompletedSession}
import catedra/data/decoders.{subject_decoder, outcome_to_string}

pub fn create_subject(db: sqlight.Connection, subject: Subject) -> Result(Nil, sqlight.Error) {
  let query = "INSERT INTO subjects (id, name, code, color, created_at) VALUES (?, ?, ?, ?, ?);"
  let code_val = case subject.code {
    Some(c) -> sqlight.text(c)
    None -> sqlight.null()
  }
  
  sqlight.query(
    query,
    on: db,
    with: [
      sqlight.text(subject.id),
      sqlight.text(subject.name),
      code_val,
      sqlight.text(subject.color),
      sqlight.text(subject.created_at),
    ],
    expecting: decode.dynamic,
  )
  |> result_to_nil
}

pub fn list_subjects(db: sqlight.Connection) -> Result(List(Subject), sqlight.Error) {
  let query = "SELECT id, name, code, color, created_at FROM subjects ORDER BY name ASC;"
  sqlight.query(query, on: db, with: [], expecting: subject_decoder())
}

pub fn save_completed_session(db: sqlight.Connection, session: CompletedSession) -> Result(Nil, sqlight.Error) {
  let query = "
    INSERT INTO sessions (id, subject_id, cycles_completed, total_focus_seconds, total_break_seconds, started_at, ended_at, outcome)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?);
  "
  sqlight.query(
    query,
    on: db,
    with: [
      sqlight.text(session.id),
      sqlight.text(session.subject_id),
      sqlight.int(session.cycles_completed),
      sqlight.int(session.total_focus_seconds),
      sqlight.int(session.total_break_seconds),
      sqlight.text(session.started_at),
      sqlight.text(session.ended_at),
      sqlight.text(outcome_to_string(session.outcome)),
    ],
    expecting: decode.dynamic,
  )
  |> result_to_nil
}

fn result_to_nil(res: Result(List(a), sqlight.Error)) -> Result(Nil, sqlight.Error) {
  case res {
    Ok(_) -> Ok(Nil)
    Error(e) -> Error(e)
  }
}
