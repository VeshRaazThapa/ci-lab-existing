CREATE TABLE reports (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  trail text NOT NULL REFERENCES trails (slug),
  condition text NOT NULL,
  note text NOT NULL DEFAULT ''
);
