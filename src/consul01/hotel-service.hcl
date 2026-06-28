service {
  name = "hotel-service"
  id   = "hotel-service-1"
  port = 8082

  check {
    name     = "hotel-service health"
    tcp      = "localhost:8082"
    interval = "10s"
    timeout  = "2s"
  }
}
