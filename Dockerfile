# ─── Stage 1: Build ───────────────────────────────────────────────────────────
FROM public.ecr.aws/amazonlinux/amazonlinux:2023 AS builder

RUN dnf update -y && \
    dnf install -y java-17-amazon-corretto-devel findutils tar gzip unzip maven && \
    dnf clean all

WORKDIR /builder

# Download required JARs via Maven dependency:get
RUN mkdir -p /builder/lib && \
    mvn -B dependency:get \
        -Dartifact=com.mysql:mysql-connector-j:8.0.33 \
        -Ddest=/builder/lib/mysql-connector-java.jar && \
    mvn -B dependency:get \
        -Dartifact=org.netbeans.external:AbsoluteLayout:RELEASE180 \
        -Ddest=/builder/lib/AbsoluteLayout.jar

# Copy source files
COPY src/ /builder/src/
COPY manifest.mf /builder/manifest.mf

# Compile all Java sources
RUN mkdir -p /builder/build/classes && \
    find /builder/src -name "*.java" > /builder/sources.txt && \
    javac -source 11 -target 11 \
          -cp "/builder/lib/mysql-connector-java.jar:/builder/lib/AbsoluteLayout.jar" \
          -d /builder/build/classes \
          @/builder/sources.txt

# Package into a JAR
RUN mkdir -p /builder/dist && \
    printf 'Main-Class: login\nClass-Path: lib/mysql-connector-java.jar lib/AbsoluteLayout.jar\n' > /builder/MANIFEST.MF && \
    jar cfm /builder/dist/Book_Managment.jar /builder/MANIFEST.MF \
        -C /builder/build/classes .

# ─── Stage 2: Runtime ─────────────────────────────────────────────────────────
FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN dnf update -y && \
    dnf install -y java-17-amazon-corretto findutils shadow-utils && \
    dnf clean all

RUN groupadd -r appuser && useradd -r -g appuser appuser

WORKDIR /app

COPY --from=builder /builder/dist/Book_Managment.jar /app/Book_Managment.jar
COPY --from=builder /builder/lib/ /app/lib/
RUN chown -R appuser:appuser /app

USER appuser

# NOTE: This is a Java Swing desktop GUI application.
# It requires a graphical display (X11/DISPLAY) to render windows.
# In a headless container environment (ECS/EKS) it will not display a GUI.
CMD ["java", "-cp", "/app/Book_Managment.jar:/app/lib/mysql-connector-java.jar:/app/lib/AbsoluteLayout.jar", "login"]
