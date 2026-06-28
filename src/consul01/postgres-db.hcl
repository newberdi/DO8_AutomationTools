service {
  name = "postgres-db"
  id   = "postgres-db-1"
  port = 5432

  check {
    name     = "postgres TCP check"
    tcp      = "localhost:5432"
    interval = "10s"
    timeout  = "2s"
  }
}
