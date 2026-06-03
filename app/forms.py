from django import forms
from .models import Post


class PostForm(forms.ModelForm):
    title = forms.CharField(
        max_length=100,
        required=True,
        widget=forms.TextInput(attrs={
            "class": "form-control",
            "placeholder": "Enter post title",
        }),
        help_text="Maximum 100 characters",
    )
    body = forms.CharField(
        required=True,
        widget=forms.Textarea(attrs={
            "class": "form-control",
            "rows": 10,
            "placeholder": "Enter post content",
        }),
        help_text="Post content",
    )

    class Meta:
        model = Post
        fields = ["title", "body"]

    def clean_title(self):
        title = self.cleaned_data.get("title", "").strip()
        if not title:
            raise forms.ValidationError("Title cannot be empty or contain only whitespace")
        return title

    def clean_body(self):
        body = self.cleaned_data.get("body", "").strip()
        if not body:
            raise forms.ValidationError("Body cannot be empty or contain only whitespace")
        if len(body) < 10:
            raise forms.ValidationError("Body must be at least 10 characters long")
        return body

