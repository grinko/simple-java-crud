# Docker Instructions — Book Management System

## Overview

This is a Java Swing desktop GUI application. It requires a graphical display (X11) to render its UI.
In a headless Linux container environment (e.g., ECS, EKS), the JVM will start but the Swing windows
will not render without an X11 display server or virtual framebuffer (e.g., Xvfb).

## Build

From the root of the extracted source directory:

```bash
docker build -t book-management .
```

## Run

### Headless (no display — container only, no GUI)

```bash
docker run --rm \
  -e DB_URL="jdbc:mysql://<your-mysql-host>:3306/book_management_db" \
  -e DB_USERNAME="<your-db-user>" \
  -e DB_PASSWORD="<your-db-password>" \
  book-management
```

> **Note:** Without an X11 display, the application will throw a `java.awt.HeadlessException` at startup.
> This is expected in a server/container environment.

### With X11 display (Linux desktop host)

To run the GUI locally on a Linux machine with an X11 display:

```bash
docker run --rm \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -e DB_URL="jdbc:mysql://<your-mysql-host>:3306/book_management_db" \
  -e DB_USERNAME="<your-db-user>" \
  -e DB_PASSWORD="<your-db-password>" \
  book-management
```

## Environment Variables

| Variable      | Description                                      | Required | Example                                              |
|---------------|--------------------------------------------------|----------|------------------------------------------------------|
| `DB_URL`      | MySQL JDBC connection URL                        | Yes      | `jdbc:mysql://localhost:3306/book_management_db`     |
| `DB_USERNAME` | MySQL database username                          | Yes      | `root`                                               |
| `DB_PASSWORD` | MySQL database password                          | Yes      | *(use a secret manager — do not hardcode)*           |

## Secret Handling

For production deployments, manage `DB_PASSWORD` (and optionally `DB_USERNAME`) using:

- **ECS:** [AWS Secrets Manager integration with ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
- **EKS:** [AWS Secrets Manager or KMS encryption with EKS](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

## Database Setup

Before running the application, ensure a MySQL database is available with the following schema:

```sql
CREATE DATABASE book_management_db;
USE book_management_db;

CREATE TABLE books_info (
    Book_id      INT          NOT NULL,
    Book_title   VARCHAR(100) NOT NULL,
    Edition      VARCHAR(10),
    Author       VARCHAR(100) NOT NULL,
    Published_by VARCHAR(40)  NOT NULL,
    Genre        VARCHAR(20)  NOT NULL,
    Price_in_Rs  INT          NOT NULL,
    Total_Pages  INT          NOT NULL,
    PRIMARY KEY (Book_id)
);
```
