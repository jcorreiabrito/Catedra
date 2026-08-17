import gleam/option.{type Option}

/// A study subject tied to a course (e.g. UFABC) or custom category.
pub type Subject {
  Subject(
    id: String,
    name: String,
    code: Option(String),
    color: String,
    created_at: String,
  )
}
