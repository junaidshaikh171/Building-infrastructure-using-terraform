#!/bin/bash
exec > /var/log/user-data.log 2>&1
set -x

# Get instance ID with IMDSv2 (token-based, works on all modern AMIs)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)

# Detect package manager and install Apache accordingly
if command -v apt-get &> /dev/null; then
    apt-get update -y
    apt-get install -y apache2
    systemctl start apache2
    systemctl enable apache2
    WEB_ROOT="/var/www/html"
elif command -v yum &> /dev/null; then
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    WEB_ROOT="/var/www/html"
elif command -v dnf &> /dev/null; then
    dnf update -y
    dnf install -y httpd
    systemctl start httpd
    systemctl enable httpd
    WEB_ROOT="/var/www/html"
fi

# Create the HTML page
cat <<EOF > $WEB_ROOT/index.html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>My Portfolio 1</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  body {
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    background: linear-gradient(135deg, #1e3c72, #2a5298);
    min-height: 100vh;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #fff;
  }
  .card {
    background: rgba(255, 255, 255, 0.08);
    border-radius: 16px;
    padding: 50px 60px;
    text-align: center;
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
    max-width: 600px;
  }
  h1 { font-size: 2.2rem; margin-bottom: 10px; color: #ffcc00; }
  .subtitle { color: #cdd9f0; font-size: 1rem; margin-bottom: 30px; }
  .info-box { background: rgba(0, 0, 0, 0.25); border-radius: 10px; padding: 20px; margin: 25px 0; }
  .info-box p { font-size: 0.95rem; color: #b8c6e0; margin-bottom: 6px; }
  .instance-id { font-size: 1.3rem; font-weight: bold; color: #4ade80; font-family: monospace; }
  .badge { display: inline-block; background: #4ade80; color: #063f1f; font-weight: 600; font-size: 0.8rem; padding: 4px 14px; border-radius: 20px; margin-top: 15px; }
</style>
</head>
<body>
  <div class="card">
    <h1>Terraform Project Server</h1>
    <p class="subtitle">Deployed with Infrastructure as Code on AWS</p>
    <div class="info-box">
      <p>EC2 Instance ID</p>
      <div class="instance-id">$INSTANCE_ID</div>
      <span class="badge">● Server Running</span>
    </div>
    <p style="margin-top:20px;">Welcome to Jack Sparrow's Channel</p>
  </div>
</body>
</html>
EOF