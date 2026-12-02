<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.3.1/dist/css/bootstrap.min.css">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.min.css" />
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
        <title>Lista de estudiantes</title>
    </head>
    <body>
        <div class="container mt-5">
            <div class="row">
                <div class ="col-sm">
        <form>
            <div class="form-group">
                <label> User</label>
                <input type="text" class="form-control" name ="user"  placeholder="Humano coloca tu user">
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" class="form-control" name ="password" placeholder="Humano coloca tu password">
            </div>
            
            <button type="submit" class="btn btn-primary" name="login" >Login</button>
        </form>
             </div>
            </div>
        </div>
    </body>
    <%
        if(request.getParameter("login") !=null){
            String user = request.getParameter("user");
            String password = request.getParameter("password");
            //HttpSession session = reques.getSession();
            if(user.equals("admin") && password.equals("admin")){
                session.setAttribute("Logueado", "1");
                session.setAttribute("user", user);
                response.sendRedirect("index.jsp");              
            }
            else{
                out.print("Humano te equivocaste user o password invalidos");
            }
        }
    %>
</html>
