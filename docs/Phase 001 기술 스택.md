# Phase 001 기술 스택

Phase 001 진행 계획에서 정한 Spring 사용을 바탕으로 구현에 사용할 기술을 정리한다. [Phase 001 진행 계획](../work/phase-001/phase.md#진행-계획)

## 확정한 기술

- **Java 21** — 서버 언어와 실행 환경으로 사용한다. 등록한 아이템 자료로 기본 루트를 계산하는 서버 로직에도 적용한다.
- **Spring Boot 4.2.0** — 서버 애플리케이션 구성과 실행에 사용한다. Spring Boot 4.2.0은 Java 21을 지원한다. [Spring Boot 시스템 요구사항](https://docs.spring.io/spring-boot/4.2/system-requirements.html)
- **Gradle 9.9.3** — 의존성 관리, 빌드, 테스트 실행에 사용한다. 프로젝트 구성 시 Gradle Wrapper에 이 버전을 지정한다. [Gradle 9.9.3 릴리스](https://docs.gradle.org/9.9.3/release-notes.html)
- **공통 테스트 도구** — `spring-boot-starter-test`에 포함된 JUnit Jupiter로 Java 단위 테스트와 Spring 통합 테스트를 작성한다. 테스트 라이브러리는 Spring Boot 4.2.0이 관리하는 버전을 사용한다. [Spring Boot 테스트 문서](https://docs.spring.io/spring-boot/4.2/reference/testing/index.html) · [의존성 관리](https://docs.spring.io/spring-boot/4.2/gradle-plugin/managing-dependencies.html)
- **MySQL Community Server 9.7.4.1 LTS** — 아이템 자료, 버전 이력, 제작 관계의 저장·조회에 사용한다. 익숙한 환경에서 조회 쿼리를 설계하고 실행 계획을 분석할 수 있어 MySQL을 선택했다. [MySQL 릴리스 노트](https://dev.mysql.com/doc/relnotes/mysql/9.7/en/news-9-7-4-1.html)
- **Docker** — 공식 `mysql:9.7.4.1` 이미지로 MySQL 서버를 실행하고 관리한다. [공식 MySQL 이미지 태그](https://github.com/docker-library/official-images/blob/master/library/mysql)
- **Spring Data JPA** — MySQL의 데이터를 저장·수정하고 조회하는 데 사용한다. 복잡한 조회는 필요에 따라 JPA 저장소에서 MySQL 네이티브 쿼리로 처리한다. [Spring Data JPA 네이티브 쿼리](https://docs.spring.io/spring-data/jpa/reference/jpa/query-methods.html)
- **Testcontainers for Java** — DB 테스트에서 같은 MySQL 이미지로 테스트 컨테이너를 띄워 JPA 저장·조회와 네이티브 쿼리를 검증한다. [Spring Boot Testcontainers 연동](https://docs.spring.io/spring-boot/4.2/reference/testing/testcontainers.html)
- **React 19.3.1 + Spring Boot REST API** — 관리자 등록·수정 화면과 임시 검색·상세 화면을 React로 만든다. 두 화면의 데이터 조회와 저장 요청은 Spring Boot REST API로 처리한다. [React 19.3.1 릴리스](https://github.com/react/react/releases/tag/v19.3.1)
- **Vite 8.4.0** — React 화면을 `dist/`의 배포용 정적 파일로 빌드한다. [Vite 8.4.0 릴리스](https://github.com/vitejs/vite/releases/tag/v8.4.0)
- **Playwright** — 실제 브라우저에서 React 화면을 테스트한다. [Playwright 문서](https://playwright.dev/docs/intro)

## 후속 작업

- 복잡한 조회는 실제 아이템 자료로 성능을 확인하고, 필요하면 조회 결과를 미리 계산해 저장하는 캐시 테이블을 검토한다.
- Spring 구현의 공통 개발 기준은 Issue #3의 세 번째 할 일에서 정한다. [Issue #3](../work/phase-001/issue-003/issue.md)
