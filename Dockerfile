# Use the official Ubuntu latest base image
FROM ubuntu:latest

# Avoid prompts from apt during the build process
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1

# Install Python 3, pip, and clean up apt packages to save space
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Force link python3 to python so your CMD scripts find the 'python' command
RUN ln -sf $(which python3) /usr/bin/python

# Set the working directory inside the container
WORKDIR /app

# Copy only the requirements file first to leverage Docker build caching
COPY requirements.txt .

# Install Python dependencies globally
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the application code
COPY . .

# Expose the application port
EXPOSE 3111

# Initialize the database and start the application
CMD ["sh", "-c", "python init_db.py && python app.py"]
