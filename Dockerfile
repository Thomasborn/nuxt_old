# Use the official Node.js image as the base image
FROM node:14

# Set the working directory inside the container
WORKDIR /app

# Copy package.json and package-lock.json to the container
COPY package*.json ./

# Install project dependencies
RUN npm install

# Copy the rest of the application code to the container
COPY . .

# Expose the port that Nuxt.js will run on
EXPOSE 3000

# Define the command to start the Nuxt.js development server
CMD ["npm", "run", "dev"]
