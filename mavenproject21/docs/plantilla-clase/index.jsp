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
            //HttpSession session = request.getSession();
            if(session.getAttribute("Logueado") == null || session.getAttribute("Logueado").equals("0")){
                response.sendRedirect("login.jsp");
            }
            Connection con = null;
            Statement st = null;
            ResultSet rs = null;

            String url = "jdbc:mysql://localhost:3307/jsp";
            String usuario = "estudiantes";//estudiantes
            String contraseña = "Uts2022";//Uts2022
            
            try{

            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(url, usuario, contraseña);
            st = con.createStatement();
            rs=st.executeQuery("SELECT * FROM `empledos`");
        %>

        <div class="container mt-5">
            <div class="row">
                <div class="col-sm">
                    <table class="table table-striped">
                        <thead>
                            <tr>
                                <th scope="col" colspan="4" class="text-center" ><h3>Empleados</h3></th>
                                <th scope="col" >
                                    <a href="crear.jsp"><i class="fa fa-user-plus" aria-hidden="true"></i></a>
                                </th>
                            </tr>
                            <tr>
                                <th scope="col">ID</th>
                                <th scope="col">Nombre</th>
                                <th scope="col">Dirección</th>
                                <th scope="col">Telefono</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>

                        <tbody>

                            <%
                                while (rs.next()) {
                            %>

                            <tr>
                                <th scope="row"><%= rs.getString(1) %>                                </th>
                                <td><%= rs.getString(2) %>   </td>
                                <td><%= rs.getString(3) %>   </td>
                                <td><%= rs.getString(4) %>   </td>
                                <td>
                                    <a href="editar.jsp?id=<%=rs.getString(1)%>&nombre=<%=rs.getString(2)%>&direccion=<%=rs.getString(3)%>&telefono=<%=rs.getString(4)%> "><i class="fa-solid fa-pencil"></i></a> 
                                    <a href="borrar.jsp?id=<%=rs.getString(1)%>" class = "lm-l"><i class="fa-solid fa-trash"></i></a> 
                                  
                                </td>                            
                            </tr>

                            <%
                                }
                            }
                            catch (Exception e){
                                out.print("Error mysql "+e);
                            }
                            %>

                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </body>
</html>
