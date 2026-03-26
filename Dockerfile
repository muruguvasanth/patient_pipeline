FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt update && apt install -y \
    python3.11 \
    python3.11-venv \
    python3-pip \
    git \
    curl \
    sudo \
    nano \
    && rm -rf /var/lib/apt/lists/*

# Create user vasanth with sudo access
RUN useradd -m -s /bin/bash vasanth && \
    echo "vasanth:vasanth123" | chpasswd && \
    usermod -aG sudo vasanth && \
    echo "vasanth ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Switch to vasanth user
USER vasanth
WORKDIR /home/vasanth/patient-pipeline

# Setup Python virtual environment
RUN python3.11 -m venv /home/vasanth/venv
ENV PATH="/home/vasanth/venv/bin:$PATH"

# Copy and install Python dependencies
COPY --chown=vasanth:vasanth requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project files
COPY --chown=vasanth:vasanth . .

# Create required directories
RUN mkdir -p s3_local/input s3_local/output queue logs data

CMD ["python3", "main.py"]