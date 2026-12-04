# 개발 DB

Docker Desktop의 Linux 엔진에서 공식 `mysql:9.7.4.1` 이미지를 실행한다. 아래 명령은 Windows의 CMD 또는 PowerShell에서 저장소 루트를 열고 실행한다.

## 접속 설정

저장소 루트에 `.env`가 없으면 [`.env.example`](../.env.example)을 복사한다.

CMD

```bat
if not exist .env copy .env.example .env
```

PowerShell

```powershell
if (-not (Test-Path -LiteralPath '.env')) {
    Copy-Item -LiteralPath '.env.example' -Destination '.env'
}
```

`.env`에서 다음 값을 설정한다. 이 파일은 Git에서 제외된다.

| 변수 | 값 |
| --- | --- |
| `MYSQL_DATABASE` | 개발 DB 이름. 예시 값은 `lumiawiki`다. |
| `MYSQL_USER` | 개발용 계정 이름. 예시 값은 `lumiawiki`다. |
| `MYSQL_HOST_PORT` | Windows에서 접속할 포트. 기본값은 `3306`이다. |
| `MYSQL_PASSWORD` | 개발용 계정 비밀번호. 직접 입력한다. |
| `MYSQL_ROOT_PASSWORD` | `root` 계정 비밀번호. 별도로 입력한다. |

비밀번호에 `$`나 공백이 있으면 값 전체를 작은따옴표로 감싼다. 값 안의 작은따옴표는 `\'`로 입력한다. [Docker Compose `.env` 문법](https://docs.docker.com/compose/how-tos/environment-variables/variable-interpolation/#env-file-syntax)

## 시작

Docker Desktop을 실행하고 Linux 엔진이 준비되면 아래 명령으로 설정을 검사하고 MySQL을 시작한다. 두 셸에서 명령은 같다. 설정 검사에 성공한 뒤 시작 명령을 실행한다.

```text
docker compose config --quiet
docker compose up -d
docker compose ps
```

첫 실행에서는 MySQL이 데이터 디렉터리와 계정을 초기화한다. 바로 접속할 수 없으면 `docker compose logs mysql`로 초기화 상태를 확인한다.

## 접속

아래 명령으로 컨테이너에 들어 있는 MySQL 클라이언트를 실행한다. `.env`에서 계정과 DB 이름을 바꿨다면 명령의 `lumiawiki` 두 곳에 각각 해당 값을 넣는다. 비밀번호는 프롬프트에 `MYSQL_PASSWORD` 값을 입력한다.

```text
docker compose exec mysql mysql --protocol=TCP --host=127.0.0.1 --port=3306 --user=lumiawiki --password lumiawiki
```

Windows에 MySQL 클라이언트가 설치되어 있으면 호스트에서도 접속할 수 있다. `MYSQL_HOST_PORT`를 바꿨다면 이 명령의 `--port`에 설정한 값을 넣는다.

```text
mysql --protocol=TCP --host=127.0.0.1 --port=3306 --user=lumiawiki --password lumiawiki
```

접속한 뒤 `SELECT VERSION();`으로 실행 중인 MySQL 버전을 확인하고, `exit`로 접속을 종료한다.

`mysql:9.7.4.1` 이미지에서 `SELECT VERSION();`은 `9.7.4`를 반환한다. 패치가 적용된 서버 패키지 버전은 `docker compose exec mysql rpm -q mysql-community-server-minimal`로 확인할 수 있다. 확인한 패키지 버전은 `9.7.4.1-1.el9`다. [MySQL 9.7.4.1 릴리스 노트](https://dev.mysql.com/doc/relnotes/mysql/9.7/en/news-9-7-4-1.html)

## 중지와 데이터 보관

```text
docker compose stop
```

DB 파일은 컨테이너의 `/var/lib/mysql`에 연결한 `mysql-data` 볼륨에 보관된다. 중지 후 `docker compose up -d`로 다시 시작하면 같은 볼륨을 사용한다. Windows의 디스크 이미지 위치는 Docker Desktop 설정의 **Resources → Advanced → Disk image location**에서 확인할 수 있다. [Docker Desktop 설정](https://docs.docker.com/desktop/settings-and-maintenance/settings/)

`docker compose down -v`는 볼륨과 개발 DB 데이터를 삭제한다. [Docker Compose 종료 옵션](https://docs.docker.com/reference/cli/docker/compose/down/)

이미 초기화한 DB의 비밀번호를 바꾸려면 MySQL에서 `ALTER USER`로 계정 비밀번호를 변경한 뒤 `.env`에 새 값을 반영한다. [공식 MySQL 이미지 환경 변수](https://github.com/docker-library/docs/blob/master/mysql/README.md#environment-variables)
