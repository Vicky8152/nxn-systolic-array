FROM python:3.11-slim

# Install Icarus Verilog
RUN apt-get update && apt-get install -y iverilog \
    && rm -rf /var/lib/apt/lists/*

# Set project directory
WORKDIR /app

# Copy project files
COPY . .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Run from website folder
WORKDIR /app/website

# Start Flask application using Gunicorn
CMD ["sh", "-c", "gunicorn --bind 0.0.0.0:${PORT:-10000} app:app"]