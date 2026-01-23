# ============================================
# OpenTofu Demo - S3 Static Website
# ============================================
# Simple, visual demo for GitOps interview

terraform {
  required_version = ">= 1.0.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Random suffix for unique bucket name
resource "random_id" "suffix" {
  byte_length = 4
}

locals {
  bucket_name = "pipecd-demo-site-${random_id.suffix.hex}"
}

# ============================================
# S3 BUCKET - Static Website
# ============================================
resource "aws_s3_bucket" "website" {
  bucket = local.bucket_name

  tags = {
    Name      = "PipeCD Demo Website"
    ManagedBy = "OpenTofu-GitOps"
  }
}

resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

resource "aws_s3_bucket_public_access_block" "website" {
  bucket = aws_s3_bucket.website.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "website" {
  bucket = aws_s3_bucket.website.id
  
  depends_on = [aws_s3_bucket_public_access_block.website]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.website.arn}/*"
      }
    ]
  })
}

# ============================================
# HTML FILES - Change these to demo GitOps!
# ============================================
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.website.id
  key          = "index.html"
  content_type = "text/html"
  
  content = <<-HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>PipeCD GitOps Demo</title>
        <style>
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body {
                font-family: 'Segoe UI', system-ui, sans-serif;
                background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
                min-height: 100vh;
                display: flex;
                justify-content: center;
                align-items: center;
                color: #fff;
            }
            .container {
                text-align: center;
                padding: 40px;
                background: rgba(255,255,255,0.1);
                border-radius: 20px;
                backdrop-filter: blur(10px);
                box-shadow: 0 8px 32px rgba(0,0,0,0.3);
                max-width: 600px;
            }
            h1 {
                font-size: 2.5rem;
                margin-bottom: 20px;
                background: linear-gradient(90deg, #00d9ff, #00ff88);
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
            }
            .version {
                font-size: 3rem;
                font-weight: bold;
                color: #00ff88;
                margin: 20px 0;
            }
            .info {
                background: rgba(0,217,255,0.2);
                padding: 20px;
                border-radius: 10px;
                margin: 20px 0;
            }
            .tech-stack {
                display: flex;
                justify-content: center;
                gap: 20px;
                margin-top: 30px;
                flex-wrap: wrap;
            }
            .tech {
                background: rgba(255,255,255,0.1);
                padding: 10px 20px;
                border-radius: 20px;
                font-size: 0.9rem;
            }
            .footer {
                margin-top: 30px;
                opacity: 0.7;
                font-size: 0.9rem;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>🚀 PipeCD GitOps Demo</h1>
            
            <div class="version">v1.0.0</div>
            
            <div class="info">
                <p><strong>This website is deployed via GitOps!</strong></p>
                <p>Change the code in Git → PipeCD deploys automatically</p>
            </div>
            
            <div class="tech-stack">
                <span class="tech">OpenTofu</span>
                <span class="tech">PipeCD</span>
                <span class="tech">AWS S3</span>
                <span class="tech">GitOps</span>
            </div>
            
            <div class="footer">
                <p>Managed by OpenTofu Plugin | Built by Sagnik</p>
            </div>
        </div>
    </body>
    </html>
  HTML
}

resource "aws_s3_object" "error" {
  bucket       = aws_s3_bucket.website.id
  key          = "error.html"
  content_type = "text/html"
  
  content = <<-HTML
    <!DOCTYPE html>
    <html>
    <head>
        <title>Error - PipeCD Demo</title>
        <style>
            body { font-family: sans-serif; text-align: center; padding: 50px; background: #1a1a2e; color: #fff; }
            h1 { color: #ff6b6b; }
        </style>
    </head>
    <body>
        <h1>404 - Page Not Found</h1>
        <p>This page doesn't exist in our GitOps repo!</p>
    </body>
    </html>
  HTML
}

# ============================================
# OUTPUTS
# ============================================
output "website_url" {
  value       = "http://${aws_s3_bucket_website_configuration.website.website_endpoint}"
  description = "🌐 Visit this URL to see your GitOps-deployed website!"
}

output "bucket_name" {
  value       = aws_s3_bucket.website.id
  description = "S3 bucket name"
}
