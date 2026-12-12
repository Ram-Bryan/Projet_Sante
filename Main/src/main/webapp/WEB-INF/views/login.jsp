<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Connexion | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body class="login-page">
    <main class="login-shell">
        <section class="login-aside">
            <p class="eyebrow">ESPACE SANTE</p>
            <h1>Le suivi, en toute simplicite.</h1>
            <p>Connectez-vous pour acceder à votre espace personnel.</p>
            <span class="aside-mark" aria-hidden="true">+</span>
        </section>
        <section class="login-panel">
            <p class="eyebrow">ACCES SECURISE</p>
            <h2>Connexion</h2>
            <p class="muted">Utilisez votre adresse e-mail et votre mot de passe.</p>
            <% String error = (String) request.getAttribute("error");
               String email = (String) request.getAttribute("email");
               if (error != null) { %>
                <p class="alert" role="alert"><%= error %></p>
            <% } %>
            <form action="<%= request.getContextPath() %>/login" method="post" class="form-stack">
                <label for="email">Adresse e-mail</label>
                <input id="email" name="email" type="email" autocomplete="username" required
                      value="<%= email == null ? "" : email %>">
                  <label for="mdp">Mot de passe</label>
                  <input id="mdp" name="mdp" type="password" autocomplete="current-password" required>
                <button class="button button-primary button-wide" type="submit">Se connecter</button>
            </form>
            <div class="demo-credentials">
                <p>Comptes de demonstration</p>
                <span><strong>Admin :</strong> admin@gmail.com / admin123</span>
                <span><strong>Patient :</strong> jean@gmail.com / jean123</span>
                <span><strong>Medecin :</strong> rakoto@gmail.com / rakoto123</span>
            </div>
        </section>
    </main>
</body>
</html>