# from django.shortcuts import render

# Create your views here.
from django.shortcuts import redirect
from django.contrib.auth import login
from django.views.generic import CreateView
from django.urls import reverse_lazy
from typing import override
from .forms import CustomUserCreationForm


# Create your views here.
class RegisterView(CreateView):
    form_class = CustomUserCreationForm
    success_url = reverse_lazy('accounts:login')
    template_name = "accounts/register.html"

    # If the visitor already has a logged-in session, they are sent to / and never see the form
    @override
    def dispatch(self, request, *args, **kwargs):
        """
        If the visitor already has a logged-in session, they are sent to / and never see the form
         dispatch decides whether this visitor may use the page.
        """
        if request.user.is_authenticated:
            return redirect("/")
        return super().dispatch(request, *args, **kwargs)

    # form_valid runs after the submitted form passes validation:
    @override
    def form_valid(self, form):
        response = super().form_valid(form)
        login(self.request, self.object)
        return redirect("/")
    
# Valid data calls form_valid. Django's version saves the user with form.save(),
#  which inserts the row and hashes the password.

# Invalid data calls form_invalid. That path redisplays accounts/register.html with the errors.
#  A mismatched password, a taken username, or a bad email stops there. form_valid and login never run.