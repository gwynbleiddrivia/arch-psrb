# Use an official lightweight Java image
FROM eclipse-temurin:17-jdk-alpine

# Set the working directory inside the container
WORKDIR /app

# We don't copy the code here because docker-compose is doing it via "volumes"!
# This keeps the image tiny and relies on your live EndeavourOS files.

# The command to run when the container starts
# It uses the Maven wrapper to boot the app with live-reload enabled
CMD ["./mvnw", "spring-boot:run", "-Dspring-boot.run.jvmArguments='-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005'"]
