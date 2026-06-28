## Part 1. Удаленное конфигурирование узла через Ansible

### 1) Создаем с помощью Vagrant три машины — manager, node01, node02. Прокидываем порты node01 на локальную машину для доступа к пока еще не развернутому микросервисному приложению

![vagrantfile](images/image_01.png)

### 2) Подготавливаем manager как рабочую станцию для удаленного конфигурирования

- Заходим на manager и проверяем подключение к node01 через ssh по приватной сети.

  Видим ошибку

  ![ssh to node01](images/image_02.png)

- [Меняем настройки](https://askubuntu.com/questions/1356521/permission-denied-publickey-while-copying-id) доступа в файле `/etc/ssh/sshd_config` на node01.

  Просто включение доступа по паролю в моем случае не работало, поэтому нужные настройки такие:
  ```
  PasswordAuthentication yes
  KbdInteractiveAuthentication yes
  ```

  ![nano sshd_config](images/image_03.png)

  Применяем настройки

  ```bash
  sudo nano /etc/ssh/sshd_config
  sudo systemctl restart sshd.service
  sudo /etc/init.d/ssh restart   # если не работает команда выше
  ```

  ![restart sshd.service](images/image_04.png)

- Сгенерировать ssh-ключ для подключения к node01 из manager (без passphrase)

  ![ssh-keygen](images/image_05.1.png)

  Теперь можно настроить вход на VM через publickey

  ```bash
  ssh-copy-id vagrant@192.168.57.11
  ```

  node01

  ![ssh works n01](images/image_05.2.png)

  node02

  ![ssh works n02](images/image_05.3.png)

- Скопировать на manager docker-compose файл и исходный код микросервисов из предыдущего проекта

  Благодаря синхронизированной папке можно просто скопировать нужные файлы в корень проекта. Или использовать команды:

  ```bash
  vagrant upload docker-compose.yml /home/vagrant/app/docker-compose.yml manager
  scp -r services vagrant@<ip>:/home/vagrant/   # ssh тоже нужно будет настраивать
  ```

  ![manager ls](images/image_06.png)

- Устанавливаем Ansible на менеджер

  ```bash
  sudo apt update && sudo apt install ansible -y
  ```

  ![install ansible](images/image_07.png)

  Создаем inventory-файл.

  ![mkdir & inventory](images/image_08.png)

- Использовать модуль `ping` для проверки подключения через Ansible

  ```bash
  ansible nodes -i inventory -m ping
  ```

  ![ansible nodes ping](images/image_09.png)

### 3) Написать первый плейбук для Ansible, который выполняет apt update, устанавливает docker, docker-compose, копирует compose-файл из manager'а и разворачивает микросервисное приложение

[first_playbook.yml](ansible01/first_playbook.yml)

Запускаем команду

```bash
ansible-playbook -i inventory playbook.yml
```

![playbook start](images/image_10.png)

Проверяем контейнеры на node01

![node01 ps](images/image_11.png)

### 4) Прогнать заготовленные тесты через postman и удостовериться, что все они проходят успешно

![postman tests](images/image_12.png)

### 5) Сформировать три роли

- роль [application](ansible01/roles/application/tasks/main.yml) выполняет развертывание микросервисного приложения при помощи docker-compose
- [apache](ansible01/roles/apache/tasks/main.yml) устанавливает и запускает стандартный apache сервер
- [postgres](ansible01/roles/postgres/tasks/main.yml) устанавливает и запускает postgres, создает базу данных с [произвольной таблицей](ansible01/roles/postgres/files/init.sql) и добавляет в нее три произвольные записи

Назначить первую роль node01 и вторые две роли node02

![roles](images/image_13.png)

Запускаем плейбук

```bash
ansible-playbook -i inventory complete.yml
```

![ansible-playbook complete.yml](images/image_14.png)

- Проверить postman-тестами работоспособность микросервисного приложения

  ![postman tests roles](images/image_15.png)

- Удостовериться в доступности apache-сервера

  ![apache](images/image_16.png)

- PostgreSQL: необходимо подключиться с локальной машины и отобразить содержимое ранее созданной таблицы с данными

  ![postgresql](images/image_17.png)

## Part 2. Service Discovery

### 1) Написать два конфигурационных файла для consul

- [consul_server.hcl](consul01/consul_server.hcl):
  - настроить агент как сервер
  - указать в `advertise_addr` интерфейс, направленный во внутреннюю сеть Vagrant

- [consul_client.hcl](consul01/consul_client.hcl):
  - настроить агент как клиент
  - указать в `advertise_addr` интерфейс, направленный во внутреннюю сеть Vagrant

### 2) Создать с помощью Vagrant четыре машины — consul_server, api, manager и db

- Прокинуть порт 8082 с api на локальную машину для доступа к пока еще не развернутому api
- Прокинуть порт 8500 с manager для доступа к ui consul

![new vagrantfile](images/image_18.png)

Настраиваем машины как в [Part 1 — подготовка manager](#2-подготавливаем-manager-как-рабочую-станцию-для-удаленного-конфигурирования) и проверяем работу ansible

![ping consul](images/image_19.png)

### 3) Написать плейбук для ansible

Общий плейбук

![base.yml](images/image_20.png)

и четыре роли:

- [install_consul_server](ansible02/roles/install_consul_server/tasks/main.yml), которая:
  - работает с consul_server
  - копирует consul_server.hcl
  - устанавливает consul и необходимые для consul зависимости
  - запускает сервис consul
- [install_consul_client](ansible02/roles/install_consul_client/tasks/main.yml), которая:
  - работает с api и db
  - копирует consul_client.hcl
  - устанавливает consul, envoy и необходимые для consul зависимости
  - запускает сервис consul и consul-envoy
- [install_db](ansible02/roles/install_db/tasks/main.yml), которая:
  - работает с db
  - устанавливает postgres и запускает его
  - создает базу данных `hotels_db`
  - (доп) копирует [postgres-db.hcl](consul01/postgres-db.hcl), который нужен для регистрации сервиса db в Consul
- [install_hotels_service](ansible02/roles/install_hotels_service/tasks/main.yml), которая:
  - работает с api
  - копирует исходный код сервиса
  - устанавливает `openjdk-8-jdk`
  - создает [глобальные переменные окружения](ansible02/roles/install_hotels_service/templates/hotel-service.service.j2):
    - `POSTGRES_HOST="127.0.0.1"`
    - `POSTGRES_PORT="5432"`
    - `POSTGRES_DB="hotels_db"`
    - `POSTGRES_USER="<имя пользователя>"`
    - `POSTGRES_PASSWORD="<пароль пользователя>"`
  - запускает собранный jar-файл командой `java -jar <путь до hotel-service>/hotel-service/target/<имя jar-файла>.jar`
  - (доп) копирует [hotel-service.hcl](consul01/hotel-service.hcl), который нужен для регистрации сервиса api в Consul

![hotel-service.service.j2](images/image_20.2.png)


Запускаем плейбук

```bash
ansible-playbook -i inventory base.yml
```

![start playbook](images/image_21.png)

### 4) Проверить работоспособность CRUD-операций над сервисом отелей

Для этой цели на основе прошлого postman теста пишем [свой](hotel_service.postman.json) и проверяем

![postman hotel](images/image_22.png)

Смотрим, что изменилось

![post hotel](images/image_23.png)

Можно проверить db отдельно

![db check](images/image_24.png)

api отдельно

![api check](images/image_25.png)

и посмотреть Consul UI

![consul services](images/image_26.png)

![consul nodes](images/image_27.png)
```