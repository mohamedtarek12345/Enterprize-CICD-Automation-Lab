FROM node:25-alpine

# Create app directory
WORKDIR /app

# Install dependencies based on package.json. Fail the build if install fails.
COPY package.json package-lock.json* ./
RUN npm ci --only=production

# Copy app source
COPY . .

# Use a non-privileged port by default (app uses PORT env or 3000).
EXPOSE 3000

CMD ["node", "app.js"]
