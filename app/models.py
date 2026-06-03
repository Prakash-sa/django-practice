from django.db import models
from django.core.exceptions import ValidationError


class Post(models.Model):
    title = models.CharField(max_length=100, blank=False)
    body = models.TextField(blank=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["-created_at"]),
        ]

    def __str__(self):
        return self.title

    def clean(self):
        if not self.title.strip():
            raise ValidationError("Title cannot be empty")
        if not self.body.strip():
            raise ValidationError("Body cannot be empty")

