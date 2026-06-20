# ─── Stage 1: Build ───────────────────────────────────────────────────────────
FROM maven:3.9.7-eclipse-temurin-17 AS build

WORKDIR /app

# Copy dependency manifest first for layer caching
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source and build the JAR (skip tests for image build)
COPY src ./src
RUN mvn clean package -DskipTests -B

# ─── Stage 2: Runtime ─────────────────────────────────────────────────────────
FROM eclipse-temurin:17-jre-jammy

WORKDIR /app

# Create a non-root user for security
RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser

# Copy the fat JAR from the build stage
COPY --from=build /app/target/twitter-app-0.0.3.jar app.jar

# Set ownership
RUN chown appuser:appgroup app.jar

USER appuser

# Spring Boot default port
EXPOSE 8080

# Use exec form to ensure proper signal handling
ENTRYPOINT ["java", "-jar", "app.jar"]
