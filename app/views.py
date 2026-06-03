from django.shortcuts import render, redirect, get_object_or_404
from .models import Post
from .forms import PostForm

# Create your views here.
def home(request):
    return render(request,"app/home.html")

def post_list(request):
    posts=Post.objects.all()
    return render(request,"app/post_list.html",{"posts":posts})

def post_detail(request,id):
    post=get_object_or_404(Post,id=id)
    return render(request,"app/post_detail.hmtl",{"post":post})

def post_delete(request,id):
    post=get_object_or_404(Post,id=id)
    post.delete()
    return redirect("post_list")

def post_create(request):
    form=PostForm(request.POST or None)
    
    if form.is_valid():
        form.save()
        return redirect("post_list")
    return render(request,"app/post_form.html",{"form":form})
