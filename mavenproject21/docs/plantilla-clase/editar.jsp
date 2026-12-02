<%@page import="java.sql.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.3.1/dist/css/bootstrap.min.css">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.min.css" />
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
        
        <title>Editar Empleado</title>
    </head>
    <body>
        <%
            String id = request.getParameter("id");
            String nombre = request.getParameter("nombre");
            String direccion = request.getParameter("direccion");
            String telefono = request.getParameter("telefono");
        %>
        
        <div class="container mt-5">
            <div class="row">
                <div class ="col-sm">
                    <form action="editar.jsp" method="GET">
                        <div class="form-group">
                          <label for="nombre">Nombre</label>
                          <input type="text" class="form-control" id="nombre" value="<%= nombre%>" name="nombre" placeholder="Nombre" required>
                        </div>
                        <div class="form-group">
                          <label for="direccion">Direccion</label>
                          <input type="text" class="form-control" id="direccion" value="<%= direccion%>" name="direccion" placeholder="Direccion" required>
                        </div>
                        <div class="form-group">
                          <label for="telefono">Telefono</label>
                          <input type="text" class="form-control" id="telefono" value="<%= telefono%>"  name="telefono" placeholder="Telefono" required>
                        </div>
                        <a href="index.jsp" class="btn btn-danger">Cancelar <i class="fa-solid fa-ban"></i></a>
                        <button type="submit" name="enviar" class="btn btn-primary">Guardar <i class="fa-regular fa-floppy-disk"></i> </button>
                        <input type="hidden" name="id" value="<%= id%>">
                    </form>
                </div>                
            </div>            
        </div>
        <%
            if(request.getParameter("enviar") != null ){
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
                    st.executeUpdate("update `empledos` set nombre='"+nombre+"' , direccion='"+direccion+"', telefono='"+telefono+"' where id='"+id+"';");
                    //request.getRequestDispatcher("index.jsp").forward(request, response);
                }catch (Exception e){
                    out.print(e);
                }    
            }
        %>
    </body>
</html>
