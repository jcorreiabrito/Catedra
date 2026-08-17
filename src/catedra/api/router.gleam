import wisp.{type Request, type Response}
import gleam/json
import gleam/http.{Get, Post}
import catedra/data/repo
import catedra/api/json_codecs.{subject_to_json}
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
    _ -> wisp.method_not_allowed([Get, Post])
  }
}
