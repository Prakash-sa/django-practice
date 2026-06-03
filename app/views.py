import logging
from django.shortcuts import render, redirect, get_object_or_404
from django.views.decorators.http import require_http_methods
from .models import Post
from .forms import PostForm

logger = logging.getLogger(__name__)


def home(request):
    return render(request, "app/home.html")


def post_list(request):
    try:
        posts = Post.objects.all().order_by("-created_at")
        return render(request, "app/post_list.html", {"posts": posts})
    except Exception as e:
        logger.error(f"Error fetching posts: {e}")
        return render(request, "app/post_list.html", {"posts": []})


def post_detail(request, id):
    try:
        post = get_object_or_404(Post, id=id)
        return render(request, "app/post_detail.html", {"post": post})
    except Exception as e:
        logger.error(f"Error fetching post {id}: {e}")
        return redirect("post_list")


@require_http_methods(["GET", "POST"])
def post_create(request):
    try:
        form = PostForm(request.POST or None)
        if form.is_valid():
            form.save()
            logger.info("New post created successfully")
            return redirect("post_list")
        return render(request, "app/post_form.html", {"form": form})
    except Exception as e:
        logger.error(f"Error creating post: {e}")
        return render(request, "app/post_form.html", {"form": PostForm()})


@require_http_methods(["GET", "POST"])
def post_delete(request, id):
    try:
        post = get_object_or_404(Post, id=id)
        post_title = post.title
        post.delete()
        logger.info(f"Post '{post_title}' deleted successfully")
        return redirect("post_list")
    except Exception as e:
        logger.error(f"Error deleting post {id}: {e}")
        return redirect("post_list")
