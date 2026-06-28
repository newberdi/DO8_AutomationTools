server = false
node_name = "{{ inventory_hostname }}"
data_dir = "/opt/consul"

bind_addr = "{{ ansible_host }}"
advertise_addr = "{{ ansible_host }}"

retry_join = ["{{ consul_server_ip }}"]
retry_interval = "10s"
retry_max = 0

log_level = "INFO" # Логировать основные события
