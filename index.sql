-- SUBCONSULTAS

-- Obtener los nombres y apellidos de los usuarios que han reservado un libro de la categoría "Fiction".
SELECT
    u.FirstName,
    u.LastName
FROM users u
WHERE u.UserID IN (
    SELECT r.UserID
    FROM reservations r
    WHERE r.BookID IN (
        SELECT b.BookID
        FROM books b
        WHERE b.CategoryID IN (
            SELECT c.CategoryID
            FROM bookcategories c
            WHERE c.CategoryName = 'Fiction'
        )
    )
);

-- Mostrar el título y autor de los libros que están prestados.
SELECT
    b.Title,
    b.Author
FROM books b
WHERE b.BookID IN (
    SELECT DISTINCT l.BookID
    FROM loans l
    WHERE l.ReturnDate IS NULL
);

-- OPERADORES DE CONJUNTO

-- Encontrar los títulos de los libros que han sido reservados, pero no prestados.
SELECT Title
FROM books
WHERE BookID IN (SELECT BookID FROM reservations)
AND BookID NOT IN (SELECT BookID FROM loans);

-- Encontrar los títulos de los libros que han sido prestados, pero no reservados.
SELECT Title
FROM books
WHERE BookID IN (SELECT BookID FROM loans)
AND BookID NOT IN (SELECT BookID FROM reservations);

-- EXPRESIONES CONDICIONALES

-- Mostrar un listado de todos los libros con un estado: "Disponible" si AvailableCopies > 0, o "Agotado" si no hay copias disponibles.
SELECT
    BookID,
    Title,
    Author,
    Genre,
    PublicationYear,
    CASE
        WHEN AvailableCopies > 0 THEN 'Disponible'
        ELSE 'Agotado'
    END AS Status,
    CategoryID
FROM books;

-- Mostrar los usuarios y clasifícalos como "Activo" si tienen libros prestados y "Sin actividad" si no.
SELECT
    *,
    CASE
        WHEN UserID IN (
            SELECT UserID
            FROM loans
            WHERE ReturnDate IS NULL
        ) THEN 'Activo'
        ELSE 'Sin actividad'
    END AS Status
FROM users;

-- ANÁLISIS AGREGADO CON GROUP BY Y HAVING

-- Encontrar las categorías con más de 3 libros.
SELECT
    c.CategoryName,
    COUNT(b.BookID) AS TotalBooks
FROM bookcategories c
JOIN books b ON c.CategoryID = b.CategoryID
GROUP BY c.CategoryName
HAVING COUNT(b.BookID) > 3;

-- Mostrar los usuarios que tienen más de 2 libros reservados.
SELECT
    u.FirstName,
    u.LastName,
    COUNT(r.ReservationID) AS TotalReservations
FROM users u
JOIN reservations r ON u.UserID = r.UserID
GROUP BY u.UserID, u.FirstName, u.LastName
HAVING COUNT(r.ReservationID) > 2;

-- INNER JOIN

-- Mostrar un listado de los nombres de usuarios y los títulos de los libros que han sido prestados.
SELECT
    FirstName,
    Title
FROM users
INNER JOIN loans ON users.UserID = loans.UserID
INNER JOIN books ON loans.BookID = books.BookID;

-- Mostrar los nombres de usuarios y los títulos de los libros que han reservado.
SELECT
    FirstName,
    Title
FROM users
INNER JOIN reservations ON users.UserID = reservations.UserID
INNER JOIN books ON reservations.BookID = books.BookID;

-- LEFT JOIN

-- Listar todos los libros junto con el nombre del usuario que los reservó, si es que existe una reserva.
SELECT
    books.Title,
    users.FirstName
FROM books
LEFT JOIN reservations ON books.BookID = reservations.BookID
LEFT JOIN users ON reservations.UserID = users.UserID;

-- Listar todos los usuarios junto con el título del libro prestado, si existe un préstamo.
SELECT
    users.FirstName,
    books.Title
FROM users
LEFT JOIN loans ON users.UserID = loans.UserID
LEFT JOIN books ON loans.BookID = books.BookID;

-- RIGHT JOIN

-- Listar todos los libros junto con los nombres de los usuarios que los han reservado, incluyendo los libros que no tienen reservas.
SELECT
    books.Title,
    users.FirstName
FROM reservations
RIGHT JOIN books ON reservations.BookID = books.BookID
LEFT JOIN users ON reservations.UserID = users.UserID;

-- Lista todos los usuarios junto con los títulos de los libros prestados, incluyendo los usuarios que no han realizado préstamos.
SELECT
    users.FirstName,
    books.Title
FROM loans
RIGHT JOIN users ON loans.UserID = users.UserID
LEFT JOIN books ON loans.BookID = books.BookID;

-- FUNCIONES ESPECIALIZADAS

-- Mostrar un listado de los títulos de los libros en mayúsculas.
SELECT UPPER(b.Title)
FROM books b;

-- Mostrar los nombres de los usuarios concatenados en un solo campo (Nombre Completo).
SELECT CONCAT(u.FirstName, ' ', u.LastName) AS NombreCompleto
FROM users u;

-- FUNCIONES DE FECHA

-- Calcular el número de días que han pasado desde que se reservó cada libro.
SELECT
    ReservationID,
    DATEDIFF(CURDATE(), ReservationDate) AS DaysPassed
FROM reservations;

-- Mostrar los préstamos que están pendientes de devolución (ReturnDate es NULL).
SELECT *
FROM loans
WHERE ReturnDate IS NULL;

-- FUNCIONES DE AGREGACIÓN

-- Calcular el total de copias disponibles para cada categoría
SELECT
    bookcategories.CategoryName,
    SUM(books.AvailableCopies) AS AvailableCopies
FROM bookcategories
INNER JOIN books ON bookcategories.CategoryID = books.CategoryID
GROUP BY bookcategories.CategoryName;

-- Encontrar el número total de libros prestados por cada usuario.
SELECT
    users.FirstName,
    users.LastName,
    COUNT(loans.LoanID) AS TotalLoans
FROM users
INNER JOIN loans ON users.UserID = loans.UserID
GROUP BY users.UserID;
