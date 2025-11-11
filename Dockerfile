FROM node:18-alpine

# Set working directory
WORKDIR /app

# Install http-server globally
RUN npm install -g http-server@14.1.1

# Copy package files
COPY package*.json ./
COPY yarn.lock ./

# Install dependencies (if needed in future)
RUN npm install --production

# Copy application files
COPY src ./src

# Expose port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:3000 || exit 1

# Start server
CMD ["http-server", "./src/", "-p", "3000", "--cors"]
