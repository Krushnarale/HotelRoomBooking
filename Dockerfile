# ============================================================
# Multi-stage Dockerfile for Grand Horizon Hotel Booking System
# Compatible with free cloud hosts (Render, Koyeb, Railway, VPS)
# Runtime: Apache Tomcat 9 + JDK 17
# Configure MySQL via env vars:
#   HOTEL_DB_URL, HOTEL_DB_USER, HOTEL_DB_PASSWORD
# ============================================================

# Stage 1: Build WAR with Maven
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# Stage 2: Run on Apache Tomcat 9 (deployed at root "/")
FROM tomcat:9.0-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/HotelRoomBooking.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
