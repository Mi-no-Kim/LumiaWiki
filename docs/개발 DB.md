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

## 스키마 적용

[스키마 SQL](../db/schema.sql)은 빈 개발 DB를 처음 준비할 때 한 번 적용한다.

1. [시작](#시작)과 [접속](#접속) 절차에 따라 MySQL에 접속한다. `SHOW FULL TABLES;` 결과가 비어 있는 것을 확인하고 `exit`로 접속을 종료한다.
2. 저장소 루트에서 사용하는 셸에 맞는 명령으로 SQL 파일을 컨테이너에 복사한다. [Docker Compose 파일 복사](https://docs.docker.com/reference/cli/docker/compose/cp/)

   CMD

   ```bat
   docker compose cp db\schema.sql mysql:/tmp/lumiawiki-schema.sql
   ```

   PowerShell

   ```powershell
   docker compose cp .\db\schema.sql mysql:/tmp/lumiawiki-schema.sql
   ```

3. 아래 명령으로 스키마를 적용한다. CMD와 PowerShell에서 명령은 같다. `--commands=ON`으로 MySQL 클라이언트의 `source` 명령을 활성화한다. `.env`에서 개발용 계정이나 DB 이름을 바꿨다면 `--user`와 `--database`에 해당 값을 넣고, 비밀번호는 프롬프트에 입력한다. [MySQL 클라이언트 명령](https://dev.mysql.com/doc/refman/9.7/en/mysql-commands.html)

   ```text
   docker compose exec mysql mysql --protocol=TCP --host=127.0.0.1 --port=3306 --default-character-set=utf8mb4 --user=lumiawiki --password --database=lumiawiki --commands=ON --execute="source /tmp/lumiawiki-schema.sql"
   ```

4. 다시 접속해 `SHOW FULL TABLES;`를 실행한다. 현재 스키마에서는 테이블 14개가 표시된다.

적용 중 오류가 나면 `SHOW FULL TABLES;`로 이미 생성된 테이블을 확인한다. 원인을 해결한 뒤 빈 개발 DB에서 다시 적용한다.

## 중지와 데이터 보관

```text
docker compose stop
```

DB 파일은 컨테이너의 `/var/lib/mysql`에 연결한 `mysql-data` 볼륨에 보관된다. 중지 후 `docker compose up -d`로 다시 시작하면 같은 볼륨을 사용한다. Windows의 디스크 이미지 위치는 Docker Desktop 설정의 **Resources → Advanced → Disk image location**에서 확인할 수 있다. [Docker Desktop 설정](https://docs.docker.com/desktop/settings-and-maintenance/settings/)

`docker compose down -v`는 볼륨과 개발 DB 데이터를 삭제한다. [Docker Compose 종료 옵션](https://docs.docker.com/reference/cli/docker/compose/down/)

이미 초기화한 DB의 비밀번호를 바꾸려면 MySQL에서 `ALTER USER`로 계정 비밀번호를 변경한 뒤 `.env`에 새 값을 반영한다. [공식 MySQL 이미지 환경 변수](https://github.com/docker-library/docs/blob/master/mysql/README.md#environment-variables)

## 이력 저장과 검증

`start_version_id`와 `end_version_id`를 함께 사용하는 테이블 이름에는 `_history`를 붙인다.

아이템과 연관 데이터의 등록·수정은 Spring 저장 서비스를 통해 수행한다. 초기 자료 등록과 일괄 수정에도 같은 저장 서비스를 사용한다.

- **Spring**은 저장 전에 필수 값, 허용 범위와 값의 조합, 참조 대상의 존재 여부, 중복을 검사한다. MySQL 제약으로 보장하는 규칙도 이때 검사한다. 버전 정렬값을 사용해 시작이 종료보다 앞서는지 확인하고, 겹침을 금지하는 이력에서는 같은 대상의 기존 구간과 비교한다. 시작 버전은 포함하고 종료 버전은 제외한다. 종료 버전이 비어 있으면 해당 구간은 이후에도 유효하다.
- **MySQL**은 스키마로 표현할 수 있는 같은 규칙을 기본 키, 고유 키, 외래 키, `NOT NULL`, `CHECK`로 다시 보장한다. 예를 들어 같은 아이템의 기본 정보 이력이 같은 버전에서 두 번 시작하거나, 제작 재료 두 칸 중 하나만 채워진 경우를 Spring에서 먼저 거절하고 MySQL 제약으로도 막는다.

Spring은 이력을 변경할 때 해당 아이템이나 지역의 기준 행을 먼저 잠근 뒤 최신 이력을 검증한다. 기존 구간 닫기와 새 구간 저장을 같은 트랜잭션에서 처리해, 같은 대상에 대한 동시 요청이 검사를 순서대로 거치도록 한다. 사전 검사 이후 MySQL 제약에 걸리면 해당 저장 트랜잭션을 롤백한다.
