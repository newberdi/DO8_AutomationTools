## D08 - Automation Tools


Using automation tools for node provisioning. Remote configuration via Ansible and Service Discovery with Consul.

### About the Project

This project is dedicated to automating infrastructure deployment and configuration. In the first part, Ansible is used to remotely configure nodes for running a microservice application, Apache, and PostgreSQL. In the second part, a Service Discovery mechanism is implemented using Consul for dynamic discovery of API and database services.

All work was performed on virtual machines running **Ubuntu Server**, created via Vagrant.

### Key Skills

The following technologies and tools were learned and applied during the project:

- **Ansible:** Writing playbooks, roles, inventory files, using modules
- **Vagrant:** Creating multi-node configurations, port forwarding, private network setup
- **Docker and Docker Compose:** Installing and running a microservice application
- **Consul:** Configuring Consul server and clients, service registration, Service Discovery
- **Envoy:** Configuring a proxy for service communication via Consul Connect
- **PostgreSQL:** Installation, database and table creation, CRUD operations
- **Apache:** Installing and running a web server
- **Java:** Building and running a Spring Boot application (hotel-service)
- **Postman:** REST API testing

### Completed Tasks

The project consists of two parts, each solving automation challenges:

#### Part 1. Remote Node Configuration via Ansible

1.  Creating three virtual machines via Vagrant: manager, node01, node02. Configuring a private network and forwarding node01 ports to the local machine.
2.  Preparing the manager as a control station: generating an SSH key, installing Ansible, creating an inventory file, verifying connectivity with the ping module.
3.  Writing a playbook to install Docker, Docker Compose, copy the compose file, and deploy the microservice application on node01.
4.  Running tests via Postman and verifying successful completion.
5.  Creating three Ansible roles:
    - `application` — deploying the microservice application via Docker Compose (assigned to node01).
    - `apache` — installing and running Apache (assigned to node02).
    - `postgres` — installing PostgreSQL, creating a database and a table with three records (assigned to node02).
6.  Verifying Apache accessibility in a browser, connecting to PostgreSQL, and displaying table contents.

#### Part 2. Service Discovery

1.  Writing Consul configuration files: `consul_server.hcl` and `consul_client.hcl`.
2.  Creating four virtual machines via Vagrant: consul_server, api, manager, db. Port forwarding for Consul UI (8500) and API (8082).
3.  Writing a playbook and four roles:
    - `install_consul_server` — installing and running Consul in server mode.
    - `install_consul_client` — installing and running Consul and Envoy in client mode on api and db.
    - `install_db` — installing PostgreSQL, creating the `hotels_db` database.
    - `install_hotels_service` — copying source code, installing JDK, configuring environment variables, and launching hotel-service.
4.  Verifying CRUD operations for the hotel service via Postman.
