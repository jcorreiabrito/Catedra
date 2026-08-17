import gleam/erlang/process
import mist
import wisp
import wisp/wisp_mist
import sqlight
import catedra/data/migrations
import catedra/api/router.{Context, handle_request}

pub fn main() {
  wisp.configure_logger()
  let secret_key_base = wisp.random_string(64)
  
  // Initialize SQLite database
  case sqlight.open("catedra.db") {
    Ok(db) -> {
      let _ = migrations.run_migrations(db)
      let ctx = Context(db: db)
      
      let handler = fn(req) { handle_request(req, ctx) }
      let assert Ok(_) =
        wisp_mist.handler(handler, secret_key_base)
        |> mist.new
        |> mist.port(8085)
        |> mist.bind("0.0.0.0")
        |> mist.start()
      
      process.sleep_forever()
    }
    Error(_) -> {
      panic as "Could not open SQLite database"
    }
  }
}
