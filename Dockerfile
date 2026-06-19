# ---- Builder Stage ----
FROM public.ecr.aws/amazonlinux/amazonlinux:2023 AS builder

RUN dnf update -y && \
    dnf install -y java-21-amazon-corretto-devel maven findutils && \
    dnf clean all

WORKDIR /builder

# Download required JARs via Maven dependency:get
RUN mkdir -p /builder/lib && \
    mvn dependency:get \
        -Dartifact=org.netbeans.external:AbsoluteLayout:RELEASE180 \
        -Ddest=/builder/lib/AbsoluteLayout.jar \
        -B && \
    mvn dependency:get \
        -Dartifact=com.mysql:mysql-connector-j:8.3.0 \
        -Ddest=/builder/lib/mysql-connector-j.jar \
        -B

# Copy source
COPY src/ /builder/src/

# Compile all Java sources
RUN mkdir -p /builder/build/classes && \
    find /builder/src -name "*.java" > /builder/sources.txt && \
    javac -source 19 -target 19 \
        -cp "/builder/lib/AbsoluteLayout.jar:/builder/lib/mysql-connector-j.jar" \
        -d /builder/build/classes \
        @/builder/sources.txt

# Package into a fat JAR
RUN mkdir -p /builder/build/jar && \
    cd /builder/build/classes && \
    jar cf /builder/build/jar/Book_Managment.jar . && \
    cd /builder/lib && \
    jar xf AbsoluteLayout.jar && \
    jar xf mysql-connector-j.jar && \
    jar uf /builder/build/jar/Book_Managment.jar -C /builder/lib . && \
    echo "Main-Class: login" > /builder/manifest.mf && \
    jar ufm /builder/build/jar/Book_Managment.jar /builder/manifest.mf

# ---- Runtime Stage ----
FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN dnf update -y && \
    dnf install -y java-21-amazon-corretto findutils && \
    dnf clean all

RUN dnf install -y shadow-utils && \
    groupadd -r appuser && useradd -r -g appuser appuser

WORKDIR /app

COPY --chown=appuser:appuser --from=builder /builder/build/jar/Book_Managment.jar /app/Book_Managment.jar

USER appuser

CMD ["java", "-jar", "/app/Book_Managment.jar"]
