resource "aws_s3_bucket" "log_archive" {
  bucket = "kiransarvesh-sudhagar-14194444-project22"

  tags = {
    Name    = "Project22"
    Project = "S3 Log Archive with Lifecycle"
  }
}

resource "aws_s3_object" "syslog" {
  bucket = aws_s3_bucket.log_archive.id
  key    = "logs/syslog.log"
  source = "syslog.log"

  etag = filemd5("syslog.log")
}

resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {
  bucket = aws_s3_bucket.log_archive.id

  rule {
    id     = "expire-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = 30
    }
  }
}

data "aws_iam_policy_document" "https_only" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.log_archive.arn,
      "${aws_s3_bucket.log_archive.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "https_only" {
  bucket = aws_s3_bucket.log_archive.id
  policy = data.aws_iam_policy_document.https_only.json
}
