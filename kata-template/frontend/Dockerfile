# Use the official Node image you just installed
FROM node:20-alpine

# Set the working directory
WORKDIR /app

# Copy the package files first (for caching efficiency)
COPY package*.json ./

# Install dependencies inside the container
RUN npm install

# The code itself is mapped via volumes in docker-compose, so we skip COPY . .

# Expose Vite's port
EXPOSE 5173

# Start Vite in network-accessible mode so your browser can see it
CMD ["npm", "run", "dev", "--", "--host"]
