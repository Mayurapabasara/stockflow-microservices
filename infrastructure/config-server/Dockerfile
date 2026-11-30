FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /workspace
COPY pom.xml .
RUN mvn --batch-mode --no-transfer-progress dependency:go-offline

COPY src ./src
RUN mvn --batch-mode --no-transfer-progress package -DskipTests

FROM eclipse-temurin:21-jre

RUN apt-get update \
    && apt-get install --yes --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --system --uid 1001 spring
WORKDIR /app
COPY --from=build --chown=spring:spring /workspace/target/*.jar app.jar

ENV CONFIG_REPOSITORY_LOCATION=file:/config-repository

USER spring
EXPOSE 8888

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
