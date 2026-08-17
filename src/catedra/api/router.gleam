import wisp.{type Request, type Response}
import gleam/json
import gleam/dynamic/decode
import gleam/http.{Get, Post}
import gleam/option.{Some, None}
import catedra/data/repo
import catedra/domain/subject.{Subject}
import catedra/api/json_codecs.{
  subject_to_json, create_subject_decoder,
}
import sqlight
import simplifile

pub type Context {
  Context(db: sqlight.Connection)
}

pub fn handle_request(req: Request, ctx: Context) -> Response {
  use _req <- wisp.handle_head(req)
  
  case wisp.path_segments(req) {
    [] -> serve_index()
    ["api", "health"] -> health_handler()
    ["api", "subjects"] -> subjects_handler(req, ctx)
    _ -> wisp.not_found()
  }
}

fn serve_index() -> Response {
  case simplifile.read("priv/static/index.html") {
    Ok(content) -> wisp.html_response(content, 200)
    Error(_) -> wisp.html_response("<h1>Catedra Backend Active</h1>", 200)
  }
}

fn health_handler() -> Response {
  let body = json.object([
    #("status", json.string("healthy")),
    #("engine", json.string("gleam-beam-otp")),
    #("service", json.string("catedra")),
  ])
  |> json.to_string
  
  wisp.json_response(body, 200)
}

fn subjects_handler(req: Request, ctx: Context) -> Response {
  case req.method {
    Get -> {
      case repo.list_subjects(ctx.db) {
        Ok(subjects) -> {
          let payload = json.array(subjects, of: subject_to_json) |> json.to_string
          wisp.json_response(payload, 200)
        }
        Error(_) -> wisp.internal_server_error()
      }
    }
    Post -> {
      use json_body <- wisp.require_json(req)
      case decode.run(json_body, create_subject_decoder()) {
        Ok(payload) -> {
          let color = case payload.color {
            Some(c) -> c
            None -> "#111111"
          }
          let subj = Subject(
            id: payload.id,
            name: payload.name,
            code: payload.code,
            color: color,
            created_at: "2026-08-17T12:00:00Z",
          )
          case repo.create_subject(ctx.db, subj) {
            Ok(_) -> {
              let res = subject_to_json(subj) |> json.to_string
              wisp.json_response(res, 201)
            }
            Error(_) -> wisp.internal_server_error()
          }
        }
        Error(_) -> wisp.bad_request("Invalid payload")
      }
    }
    _ -> wisp.method_not_allowed([Get, Post])
  }
}
