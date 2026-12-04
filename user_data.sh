#!/bin/bash
dnf update -y
dnf install -y nginx
systemctl enable nginx
systemctl start nginx

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
IID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)
HOST=$(hostname -f)

cat > /usr/share/nginx/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>AWS Terraform Infra</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<style>
body{background:#0f172a;color:#e2e8f0}
.card{background:#1e293b;color:#e2e8f0;border:0;border-radius:16px}
.card h5{color:#fff}
#badge{font-size:1.1rem}
.card h5{color:#ffffff !important}
.card h6{color:#94a3b8 !important}
</style>
</head>
<body>
<nav class="navbar navbar-dark bg-dark"><div class="container">
<span class="navbar-brand">AWS Infra with Terraform</span><span id="clock" class="text-secondary"></span>
</div></nav>
<div class="container py-5">
 <div class="text-center mb-5">
  <h1 class="fw-bold">VPC + ALB + Auto Scaling</h1>
  <p class="text-secondary">Built with Terraform by Lokendra Pandit</p>
  <span id="badge" class="badge rounded-pill px-4 py-2">Served by __IID__</span>
 </div>
 <div class="row g-4">
  <div class="col-md-4"><div class="card p-4 h-100"><h6 class="text-secondary">Instance ID</h6><h5>__IID__</h5></div></div>
  <div class="col-md-4"><div class="card p-4 h-100"><h6 class="text-secondary">Availability Zone</h6><h5>__AZ__</h5></div></div>
  <div class="col-md-4"><div class="card p-4 h-100"><h6 class="text-secondary">Hostname</h6><h5>__HOST__</h5></div></div>
 </div>
 <div class="text-center mt-5">
  <p class="text-secondary">Refresh karo, ALB dusre instance par bhejega aur colour badal jayega.</p>
  <button class="btn btn-primary" onclick="location.reload()">Refresh</button>
 </div>
</div>
<script>
var id="__IID__",h=0;
for(var i=0;i<id.length;i++){h=(h*31+id.charCodeAt(i))%360;}
document.getElementById("badge").style.background="hsl("+h+",70%,45%)";
function t(){document.getElementById("clock").textContent=new Date().toLocaleTimeString();}
t();setInterval(t,1000);
</script>
</body>
</html>
HTML

sed -i "s/__IID__/$IID/g; s/__AZ__/$AZ/g; s/__HOST__/$HOST/g" /usr/share/nginx/html/index.html
