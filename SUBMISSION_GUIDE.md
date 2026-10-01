# Полное руководство по сдаче проекта Inception в Школе 42

Это подробный пошаговый гайд: от создания и настройки виртуальной машины на рабочем месте в кластере 42 до успешной сдачи проекта пирам на максимальный балл с бонусами.

---

## 1. Подготовка виртуальной машины (ВМ) в 42

В кластере 42 проект Inception обязательно должен запускаться **внутри виртуальной машины** (требование сабджекта: *This project needs to be done on a Virtual Machine*).

### Выбор гипервизора:
- На iMac / macOS в кластере: используйте **VirtualBox** или **UTM**.
- На Linux машинах в кластере: используйте **VirtualBox** или **KVM / QEMU**.

### Создание ВМ в VirtualBox:
1. **Дистрибутив**: Скачайте образ **Debian 11 (Bullseye)** или **Debian 12 (Bookworm)** Netinst ISO (или используйте образ, доступный локально на машинах 42 в папке sgoinfre / goinfre).
2. **Параметры ВМ**:
   - **RAM**: 2048 MB – 4096 MB (2-4 ГБ).
   - **CPU**: 2 ядра.
   - **Диск**: 15–20 ГБ (динамический VDI). *Совет: создавайте диск ВМ в директории `/goinfre` или `/sgoinfre`, чтобы не переполнять квоту профиля!*
3. **Установка Debian**:
   - Выберите `Install` (текстовый установщик) или `Graphical Install`.
   - Имя пользователя: укажите ваш **логин в 42** (например, `mikhail`). Это критично, так как данные должны сохраняться в `/home/login/data`.
   - При выборе компонентов ПО (`Software selection`): снимите галочку с Desktop Environment (графическая оболочка не обязательна и экономит RAM), оставьте только **SSH server** и **Standard system utilities**.

---

## 2. Настройка виртуальной машины после установки

### 2.1. Добавление пользователя в sudo
Войдите под `root` в консоли ВМ:
```bash
su -
apt-get update && apt-get install -y sudo
usermod -aG sudo <ваш_логин>
exit
```
Перезайдите под своим логином (`mikhail`).

### 2.2. Установка Docker, Docker Compose и Make
Выполните установку необходимых пакетов в Debian:
```bash
sudo apt-get update
sudo apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    git \
    make \
    openssl \
    ftp \
    docker.io \
    docker-compose-plugin

# Добавляем пользователя в группу docker, чтобы не вводить sudo docker
sudo usermod -aG docker $USER
newgrp docker
```
Проверьте установку:
```bash
docker --version
docker compose version
make --version
```

---

## 3. Настройка сети и проброса портов (Port Forwarding)

Чтобы заходить на сайт `https://<login>.42.fr` из браузера хост-машины (iMac в 42):

### Вариант А: Проброс портов в VirtualBox (Рекомендуется)
1. Выключите ВМ или откройте её настройки: `Settings` -> `Network` -> `Adapter 1`.
2. Тип подключения: **NAT**.
3. Нажмите кнопку **Port Forwarding** (Проброс портов) и добавьте правила:
   - **SSH**: Host Port `2222`, Guest Port `22`
   - **HTTPS**: Host Port `443`, Guest Port `443`
   - **FTP**: Host Port `21`, Guest Port `21`
   - **FTP Passive**: Host Port `40000-40005`, Guest Port `40000-40005`
   *(Если порт 443 на хосте занят или требует root-прав, можно на хосте пробросить порт 8443 -> 443).*

### Вариант Б: Сетевой мост (Bridged Adapter)
1. В настройках сети ВМ выберите **Bridged Adapter** (Сетевой мост).
2. Узнайте IP-адрес ВМ внутри неё: `ip a`.
3. В этом случае все порты ВМ напрямую доступны по её локальному IP (например, `192.168.1.50`).

### 3.1. Настройка `/etc/hosts`
Сабджект требует, чтобы сайт открывался по домену `<login>.42.fr`.

- **Внутри виртуальной машины**:
  ```bash
  echo "127.0.0.1 mikhail.42.fr" | sudo tee -a /etc/hosts
  ```

- **На хостовом компьютере (iMac 42)**:
  Откройте терминал на Mac и пропишите в `/etc/hosts`:
  ```bash
  # Если используете NAT с пробросом портов на localhost:
  echo "127.0.0.1 mikhail.42.fr" | sudo tee -a /etc/hosts

  # Если используете Bridged Adapter (где 192.168.x.x — IP вашей ВМ):
  # echo "192.168.x.x mikhail.42.fr" | sudo tee -a /etc/hosts
  ```

---

## 4. Перенос проекта на виртуальную машину

Выберите наиболее удобный способ:

### Способ 1: Через Git (Самый чистый и правильный)
Если проект уже в репозитории 42 (vogsphere / GitHub / GitLab):
```bash
# Внутри ВМ:
git clone <URL_РЕПОЗИТОРИЯ> Inception
cd Inception
```

### Способ 2: Через SCP по SSH с хостовой машины
Если проект лежит у вас на хосте (например, на Desktop):
```bash
# На хостовой машине Mac:
scp -P 2222 -r /path/to/Inception mikhail@localhost:~/Inception
```

### Способ 3: Через Shared Folder (Общую папку) VirtualBox
1. В настройках ВМ -> `Shared Folders` добавьте папку с хоста.
2. В ВМ:
   ```bash
   sudo mount -t vboxsf <имя_папки> /mnt
   cp -r /mnt/Inception ~/Inception
   ```

---

## 5. Запуск и первый тест проекта

Внутри виртуальной машины в папке проекта:

1. **Проверьте файлы секретов и конфигурации**:
   ```bash
   ls -la
   ls -la secrets/
   cat srcs/.env
   ```
   *Убедитесь, что логин в `srcs/.env` соответствует вашему логину в 42!*

2. **Запустите проект одной командой**:
   ```bash
   make
   ```
   Makefile автоматически:
   - Создаст нужные директории `/home/<login>/data/wordpress` и `/home/<login>/data/mariadb`
   - Инициализирует секреты (если отсутствовали)
   - Соберёт кастомные образы Docker (без использования `:latest`)
   - Запустит все 8 контейнеров в изолированной bridge-сети

3. **Проверьте статус контейнеров**:
   ```bash
   make status
   ```
   Все 8 сервисов должны иметь статус `Up`.

---

## 6. Чеклист для успешной защиты (Peer-Evaluation)

Во время защиты проверяющий пойдет строго по официальному evaluation sheet. Вот точный список проверок и ответов на вопросы:

### 1. Предварительные проверки (Git repository)
- [ ] В репозитории лежат: `Makefile`, `README.md`, `USER_DOC.md`, `DEV_DOC.md`, папка `srcs/`.
- [ ] **КРИТИЧНО**: В репозитории **НЕТ паролей в открытом виде**! Директория `secrets/` и файл `srcs/.env` находятся в `.gitignore` (для проверяющего есть `.env.example`).

### 2. Проверка Makefile и сборки
- [ ] Запуск `make` собирает все образы и поднимает стек.
- [ ] Ни один Dockerfile не содержит тег `:latest` (используется `debian:bullseye`).
- [ ] Ни один образ не скачивается готовым (запрещены готовые `wordpress`, `mariadb`, `nginx` из DockerHub — только базовый дистрибутив `debian:bullseye`).

### 3. Проверка безопасности и PID 1
- [ ] Проверяющий посмотрит Dockerfiles и скрипты запуска.
- [ ] **Вопрос**: Как запущены процессы?
  - **Ответ**: Все сервисы запущены в foreground как PID 1 (через `exec`).
  - **Запрещено сабджектом**: `tail -f`, `sleep infinity`, `while true`, `bash` в качестве PID 1. В нашем проекте всё строго запускается штатными демонами (`exec nginx -g "daemon off;"`, `exec php-fpm7.4 -F`, `exec mysqld`).

### 4. Проверка NGINX и TLS
- [ ] Порт **только 443** (порт 80 отсутствует).
- [ ] Проверка версий TLS:
  ```bash
  # Должно вернуть ошибку (TLSv1.0 и 1.1 запрещены):
  curl -vk --tlsv1.1 --tls-max 1.1 https://mikhail.42.fr

  # Должно успешно подключиться (TLSv1.2 и 1.3 разрешены):
  curl -vk --tlsv1.2 https://mikhail.42.fr
  curl -vk --tlsv1.3 https://mikhail.42.fr
  ```
- [ ] В браузере открывается `https://mikhail.42.fr` (с подтверждением самоподписанного сертификата).

### 5. Проверка WordPress и пользователей
- [ ] В админке WordPress (`https://mikhail.42.fr/wp-login.php`) или через терминал:
  ```bash
  docker exec -it wordpress wp user list --allow-root --path=/var/www/html
  ```
- [ ] **Требование сабджекта**: Создано минимум два пользователя:
  1. Администратор (его имя **НЕ содержит** слово `admin` или `administrator`, в нашем случае: `mikhail_master`).
  2. Обычный пользователь (в нашем случае: `regular_peer`).

### 6. Проверка постоянства данных (Volumes & Persistence)
- [ ] Проверяющий создаст пост или комментарий на сайте WordPress.
- [ ] Выполните перезапуск контейнеров:
  ```bash
  make down
  make up
  ```
- [ ] Обновите страницу `https://mikhail.42.fr` — созданный пост остался на месте!
- [ ] Проверьте директории на хосте:
  ```bash
  ls -la /home/mikhail/data/wordpress
  ls -la /home/mikhail/data/mariadb
  ```
  Файлы базы данных и WordPress реально сохраняются на диске виртуальной машины через Docker Named Volumes.

### 7. Проверка изоляции сети
- [ ] Команда:
  ```bash
  docker network inspect inception
  ```
  Все контейнеры объединены в общую bridge-сеть `inception`. Нет использования `network_mode: host` и устаревших `--link`.

### 8. Проверка бонусов

| Бонус | Как показать проверяющему |
| :--- | :--- |
| **Redis Cache** | В терминале ВМ: `docker exec -it wordpress wp redis status --allow-root --path=/var/www/html`. Статус должен быть `Connected`. Также можно запустить монитор Redis: `docker exec -it redis redis-cli monitor` и обновить страницу сайта — в консоли побегут команды кэширования. |
| **FTP Server** | Выполните подключение: `ftp mikhail.42.fr 21` (логин: `ftpuser`, пароль из `secrets/ftp_password.txt`). Выполните `ls`, `put test.txt`. Файл появится в WordPress. |
| **Adminer** | Откройте в браузере: `https://mikhail.42.fr/adminer`. Выберите сервер `mariadb`, логин `inception_user`, пароль из `secrets/db_password.txt`, база `inception_db`. Откроются таблицы WordPress. |
| **Static Website** | Откройте: `https://mikhail.42.fr/static/`. Откроется стильный showcase на чистом Node.js (не PHP). |
| **cAdvisor** | Откройте: `https://mikhail.42.fr/cadvisor/`. Откроется дашборд Google cAdvisor с графиками потребления CPU/RAM контейнерами в реальном времени. |

### 9. Вопрос для обоснования сервиса по выбору (cAdvisor):
> **Вопрос проверяющего**: Зачем вам сервис cAdvisor и почему вы его выбрали?  
> **Ваш ответ**: *"cAdvisor (Container Advisor) разработан Google специально для системных администраторов контейнерных инфраструктур. Он собирает метрики потребления процессора, оперативной памяти, сетевого трафика и файловой системы каждого отдельного контейнера нашего кластера Inception. Это позволяет в реальном времени отслеживать состояние микросервисов и предотвращать падения стека по Out-Of-Memory (OOM)."*

### 10. Проверка полной очистки
- [ ] Выполните:
  ```bash
  make fclean
  ```
  Все контейнеры, образы, сети, тома и директория `/home/<login>/data` удаляются без остатка.

---

Поздравляем! Следуя этому чеклисту, вы гарантированно сдадите проект на максимальный балл (125/100).
