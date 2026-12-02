<%@page import="java.sql.*"%>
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

        <%
            //Datos de config de su XAMPP
                String url = "jdbc:mysql://localhost:3307/jsp";
                String usuario = "estudiantes";//estudiantes
                String contraseña = "Uts2022";//Uts2022            
                try{
                    Connection con = null;
                    Statement st = null;
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(url, usuario, contraseña);
                    st = con.createStatement();
                    st.executeUpdate("delete from `empledos` where id = '" +request.getParameter("id")+"';");
                    request.getRequestDispatcher("index.jsp").forward(request, response);
                }catch (Exception e){
                    out.print("Error mysql" +e);
                }    
        %>
    </body>
</html>