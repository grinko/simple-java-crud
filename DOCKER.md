# Docker Instructions — Book Management System

## Overview

This is a Java Swing desktop GUI application. It requires a graphical display (X11/DISPLAY) to render its windows. In a headless container environment (ECS/EKS) it will throw a `HeadlessException` at startup because no display is available.

> ⚠️ **Important:** This application is not designed for server-side deployment. It is a desktop application intended to be run on a workstation with a graphical display. Containerization is provided for packaging purposes only.

## Build

From the root of the extracted source directory:

```bash
docker build -t book-management .
```

## Run

### With a graphical display (Linux workstation with X11)

```bash
docker run --rm \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -e DB_URL=jdbc:mysql://<host>:3306/book_management_db \
  -e DB_USERNAME=<username> \
  -e DB_PASSWORD=<password> \
  book-management
```

### Headless (no display — container will exit with HeadlessException)

```bash
docker run --rm book-management
```

## Environment Variables

| Variable      | Description                          | Example                                              |
|---------------|--------------------------------------|------------------------------------------------------|
| `DB_URL`      | MySQL JDBC connection URL            | `jdbc:mysql://localhost:3306/book_management_db`     |
| `DB_USERNAME` | MySQL database username              | `root`                                               |
| `DB_PASSWORD` | MySQL database password *(secret)*   | —                                                    |

> **Secret handling:** For production use, manage `DB_PASSWORD` via:
> - **ECS:** [AWS Secrets Manager integration](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
> - **EKS:** [Secrets Manager or KMS encryption](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

## Database Setup

Before running the application, create the MySQL database and table:

```sql
CREATE DATABASE book_management_db;
USE book_management_db;

CREATE TABLE books (
  book_id       INT NOT NULL AUTO_INCREMENT,
  book_name     VARCHAR(100) NOT NULL,
  book_publisher VARCHAR(50) NOT NULL,
  book_edition  VARCHAR(50) NOT NULL,
  book_genre    VARCHAR(50) NOT NULL,
  book_price    INT NOT NULL,
  authors       VARCHAR(100) NOT NULL,
  book_pages    INT NOT NULL,
  PRIMARY KEY (book_id)
);
```

## Notes

- The application uses hardcoded credentials in `src/Project/ConnectionProvider.java`, `src/newBook.java`, and `src/sbook2.java`. These should be replaced with environment variable reads before production use.
- The login credentials are hardcoded in `src/login.java` (username: `DeptCS`, password: `abcd1234`).
- Built with Java 17 (Amazon Corretto) and compiled from Java 11 source compatibility.
- Dependencies: MySQL Connector/J 8.0.33, AbsoluteLayout RELEASE180.
