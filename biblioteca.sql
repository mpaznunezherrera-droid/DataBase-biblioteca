-- Tabla de lectores
CREATE TABLE lectores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(50),
    apellido VARCHAR(50),
    email VARCHAR(100),
    fecha_nacimiento DATE
);
select * from lectores

-- Tabla de libros
CREATE TABLE libros (
    id SERIAL PRIMARY KEY,
    nombre_libro VARCHAR(100),
    editorial VARCHAR(100),
    autor VARCHAR(100),
    isbn VARCHAR(20)
);
select * from libros

-- Tabla intermedia de prestamos
CREATE TABLE prestamos (
    id SERIAL PRIMARY KEY,
    lector_id INTEGER REFERENCES lectores(id),
    libro_id INTEGER REFERENCES libros(id),
    fecha_prestamo DATE,
    fecha_devolucion DATE
);
select * from prestamos

-- Insertar datos en tabla lectores
INSERT INTO lectores (nombre, apellido, email, fecha_nacimiento) VALUES
('Juan Alberto', 'Cortéz', 'juancortez@gmail.com', '1983-06-20'),
('Antonia', 'de los Ríos', 'antoniarios_23@yahoo.com', '1978-11-24'),
('Nicolás', 'Martin', 'nico_martin23@gmail.com', '1986-07-11'),
('Néstor', 'Casco', 'nestor_casco2331@hotmail.com', '1981-02-11'),
('Lisa', 'Pérez', 'lisperez@hotmail.com', '1994-08-11'),
('Ana Rosa', 'Estagnolli', 'anros@abcdatos.com', '1974-10-15'),
('Milagros', 'Pastoruti', 'mili_2231@gmail.com', '2001-01-22'),
('Pedro', 'Alonso', 'alonso.pedro@impermebilizantesrosario.com', '1983-09-05'),
('Arturo Ezequiel', 'Ramírez', 'artu.rama@outlook.com', '1998-03-29'),
('Juan Ignacio', 'Altarez', 'juanaltarez.223@yahoo.com', '1975-08-24');
select * from lectores

--Insertar datos en la tabla libros
INSERT INTO libros (nombre_libro, editorial, autor, isbn) VALUES
('Cementerio de animales', 'Ediciones de Mente', 'Stephen King', '4568874'),
('En el nombre de la rosa', 'Editorial España', 'Umberto Eco', '44558877'),
('Cien años de soledad', 'Sudamericana', 'Gabriel García Márquez', '7788845'),
('El diario de Ellen Rimbauer', 'Editorial Maine', 'Stephen King', '45699874'),
('La hojarasca', 'Sudamericana', 'Gabriel García Márquez', '7787898'),
('El amor en los tiempos del cólera', 'Sudamericana', 'Gabriel García Márquez', '2564111'),
('La casa de los espíritus', 'Ediciones Chile', 'Isabel Allende', '5544781'),
('Paula', 'Ediciones Chile', 'Isabel Allende', '22545447'),
('La tregua', 'Alfa', 'Mario Benedetti', '2225412'),
('Gracias por el fuego', 'Alfa', 'Mario Benedetti', '88541254');
Select * from libros

--Insertar datos en la tabla prestamos api3
--Prestamo de 5 libros a 4 lectores	
insert into prestamos (lector_id, libro_id, fecha_prestamo) values
(2, 2, CURRENT_DATE), (2, 3, CURRENT_DATE), (2, 4, CURRENT_DATE), (2, 5, CURRENT_DATE), (2, 6, CURRENT_DATE),
(3, 6, CURRENT_DATE), (3, 7, CURRENT_DATE), (3, 8, CURRENT_DATE), (3, 9, CURRENT_DATE), (3, 10, CURRENT_DATE),
(4, 2, CURRENT_DATE), (4, 3, CURRENT_DATE), (4, 4, CURRENT_DATE), (4, 5, CURRENT_DATE), (4, 6, CURRENT_DATE),
(5, 6, CURRENT_DATE), (5, 7, CURRENT_DATE), (5, 8, CURRENT_DATE), (5, 2, CURRENT_DATE), (5, 9, CURRENT_DATE) ;

--Prestamo de 3 libros a 3 lectores
insert into prestamos (lector_id, libro_id, fecha_prestamo) values
(6, 2, CURRENT_DATE), (6, 3, CURRENT_DATE), (6, 4, CURRENT_DATE),
(7, 6, CURRENT_DATE), (7, 7, CURRENT_DATE), (7, 8, CURRENT_DATE),
(8, 2, CURRENT_DATE), (8, 3, CURRENT_DATE), (8, 4, CURRENT_DATE) ;

--Prestamo de 1 libros a 2 lectores
insert into prestamos (lector_id, libro_id, fecha_prestamo) values
(9, 2, CURRENT_DATE),
(10, 6, CURRENT_DATE) ;

--Numero de prestamos de cada libro
Select libro_id, Count(*) as cantidad_prestamos
From Prestamos
Group by libro_id
Order by cantidad_prestamos Desc;

--Cantidad de prestamos de libros por lector
Select lector_id, Count(*) as cantidad_libros
From Prestamos
Group by lector_id;

--Devolucion 
Delete from prestamos
Where lector_id= 2 and libro_id= 2; 

--Promedio edad de cada lector
Select avg(extract(year from age(fecha_nacimiento))) AS promedio_edad
from Lectores;

--Lector de mayor edad
Select nombre, apellido, fecha_nacimiento
From Lectores
Order by fecha_nacimiento asc
Limit 1;

--Lector de menor edad
Select nombre, apellido, fecha_nacimiento
From Lectores
Order by fecha_nacimiento desc
Limit 1;

--Vista libros_prestamos
Create view libros_prestados AS
Select 
    Lectores.nombre AS lector_nombre,
    Lectores.apellido AS lector_apellido,
    Libros.nombre_libro AS libro_nombre,
    Libros.editorial,
    Libros.isbn,
    prestamos.fecha_prestamo
from prestamos
inner join Lectores ON prestamos.lector_id = lectores.id
inner join Libros ON prestamos.libro_id = libros.id;

--Vista de un lector especifico 
Select * from libros_prestados
where lector_nombre = 'Pedro' AND lector_apellido = 'Alonso';

-- Crear el procedimiento almacenado
CREATE OR REPLACE PROCEDURE registrar_devolucion(p_lector_id INT, p_libro_id INT) 
LANGUAGE plpgsql AS $$
BEGIN
    -- Actualizar la fecha de devolución en la tabla Prestamos
    UPDATE Prestamos
    SET fecha_devolucion = CURRENT_DATE
    WHERE lector_id = p_lector_id AND libro_id = p_libro_id AND fecha_devolucion IS NULL;
END;
$$;

-- Consulta para llamar al procedimiento
CALL registrar_devolucion(1, 1);

-- Consulta para mostrar los resultados de la tabla Prestamos
SELECT * FROM Prestamos WHERE lector_id = 1 AND libro_id = 1;




-- Crear la tabla de logs
CREATE TABLE LogDevoluciones (
    id SERIAL PRIMARY KEY,
    lector_id INT,
    libro_id INT,
    fecha_devolucion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Crear el trigger
CREATE OR REPLACE FUNCTION registrar_log_devolucion() 
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO LogDevoluciones (lector_id, libro_id, fecha_devolucion)
    VALUES (NEW.lector_id, NEW.libro_id, CURRENT_TIMESTAMP);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Asociar el trigger a la tabla Prestamos
CREATE TRIGGER after_devolucion
AFTER UPDATE OF fecha_devolucion ON Prestamos
FOR EACH ROW
WHEN (OLD.fecha_devolucion IS NULL AND NEW.fecha_devolucion IS NOT NULL)
EXECUTE FUNCTION registrar_log_devolucion();

-- Efectuar tres devoluciones de libros y mostrar los registros de la tabla de logs
CALL registrar_devolucion(2, 6);
CALL registrar_devolucion(3, 1);
CALL registrar_devolucion(4, 7);

-- Consultar la tabla de logs
SELECT * FROM LogDevoluciones;

-- Consulta de selección de la tabla de unión entre lectores y libros
SELECT * FROM Prestamos WHERE fecha_devolucion IS NOT NULL;

-- Crear la función
CREATE OR REPLACE FUNCTION libros_prestados() 
RETURNS INT AS $$
DECLARE
    cantidad INT;
BEGIN
    SELECT COUNT(*)
    INTO cantidad
    FROM Prestamos
    WHERE fecha_devolucion IS NULL;
    RETURN cantidad;
END;
$$ LANGUAGE plpgsql;






