# NOTE: This application is a Java Swing desktop GUI application.
# It requires a graphical display environment (X11/screen) to run and
# is NOT suitable for deployment in a headless Linux container (ECS/EKS).
# This Dockerfile is provided for completeness only.
#
# Missing dependencies (not bundled in the repository):
#   - NetBeans AbsoluteLayout library (libs.absolutelayout.classpath)
#   - MySQL Connector/J JAR (libs.MyLibrary.classpath)
#
# To run this application, use a desktop environment with NetBeans IDE on Windows/Linux/macOS.

FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN dnf update -y && \
    dnf install -y java-17-amazon-corretto-devel ant findutils && \
    dnf clean all

RUN dnf install -y shadow-utils && \
    groupadd -r appuser && useradd -r -g appuser appuser

WORKDIR /app

COPY --chown=appuser:appuser . .

USER appuser

# The application requires a graphical display and external library JARs
# (MySQL Connector/J and NetBeans AbsoluteLayout) that are not bundled
# in this repository. It cannot be started in a headless container.
CMD ["java", "-version"]
