# Docker Instructions — Book Management System

## ⚠️ Important Notice

This application is a **Java Swing desktop GUI application**. It requires a graphical display environment (X11/screen) to run and is **not suitable for headless deployment** in ECS or EKS containers.

The Dockerfile provided here packages the application runtime environment only. To run the full application with its GUI, a desktop environment with a display server is required.

**Missing dependencies (not bundled in the repository):**
- NetBeans `AbsoluteLayout` library (`libs.absolutelayout.classpath`)
- MySQL Connector/J JDBC driver JAR (`libs.MyLibrary.classpath`)

These must be added to the classpath before the application can be compiled and run.

---

## Build

From the root of the extracted source directory:

```bash
docker build -t book-management .
```

## Run

```bash
docker run --rm book-management
```

This will print the Java version and exit. The full application cannot run without a graphical display and the required library JARs.

---

## Environment Variables

| Variable      | Description                                      | Required |
|---------------|--------------------------------------------------|----------|
| `DB_URL`      | MySQL JDBC URL (e.g. `jdbc:mysql://host:3306/db`) | Yes      |
| `DB_USERNAME` | MySQL database username                          | Yes      |
| `DB_PASSWORD` | MySQL database password                          | Yes      |

> 🔐 **Secret handling:** For production deployments, manage `DB_PASSWORD` and other credentials using:
> - **ECS:** [AWS Secrets Manager integration with ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/secrets-envvar-secrets-manager.html)
> - **EKS:** [Secrets Manager or KMS encryption for EKS](https://docs.aws.amazon.com/eks/latest/userguide/security-k8s.html)

---

## Notes

- Java 17 (Amazon Corretto) is used as the runtime.
- The application was originally developed with NetBeans 17 on Windows.
- To run the full GUI application, use NetBeans IDE on a desktop environment with MySQL Server installed.
