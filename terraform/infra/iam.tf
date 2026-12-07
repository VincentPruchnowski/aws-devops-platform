# Trust policy: WHO may use this role -> the EC2 service
data "aws_iam_policy_document" "ec2_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "web" {
  name               = "${var.project}-web-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role_policy.json
}

# Permission policy: WHAT the role may do -> only objects in the photo bucket
data "aws_iam_policy_document" "web_photos" {
  statement {
    sid = "PhotoObjects"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = ["${aws_s3_bucket.photos.arn}/*"]
  }
}

resource "aws_iam_role_policy" "web_photos" {
  name   = "photos-bucket-access"
  role   = aws_iam_role.web.id
  policy = data.aws_iam_policy_document.web_photos.json
}

# Instance profile: attaches the role to an EC2 server
resource "aws_iam_instance_profile" "web" {
  name = "${var.project}-web-profile"
  role = aws_iam_role.web.name
}
