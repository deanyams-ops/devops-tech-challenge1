
# Start with an official Node.js 16 image
FROM node:16-alpine

# Create the working directory inside the container
WORKDIR /app

# Copy package files into the container
COPY package*.json ./

# Install backend dependencies
RUN npm ci --omit=dev

# Copy the rest of the backend application
COPY . .

# Tell Docker the application uses port 8080
EXPOSE 8080

# Start the backend application
CMD ["npm", "start"]

