import random
import sqlite3
from datetime import date, timedelta
from pathlib import Path

from faker import Faker


RAIZ = Path(__file__).resolve().parent
SEMILLA = 42
CATEGORIAS = [
    ("Microcontroladores", 400, 4500),
    ("Sensores", 150, 2600),
    ("Cables", 100, 1100),
    ("Pantallas", 500, 7000),
    ("Conectores", 50, 900),
    ("Fuentes de alimentación", 800, 9500),
]
LOCALIDADES = [
    ("Reus", "Tarragona"),
    ("Tarragona", "Tarragona"),
    ("Barcelona", "Barcelona"),
    ("Girona", "Girona"),
    ("Lleida", "Lleida"),
    ("Valencia", "Valencia"),
    ("Zaragoza", "Zaragoza"),
    ("Madrid", "Madrid"),
]


def generar():
    random.seed(SEMILLA)
    Faker.seed(SEMILLA)
    faker = Faker("es_ES")
    esquema = (RAIZ / "sql/01_esquema.sql").read_text(encoding="utf-8")
    destino = RAIZ / "data/shoppy.db"
    destino.parent.mkdir(exist_ok=True)

    # Preparamos los datos en memoria y guardamos la base al final.
    conexion = sqlite3.connect(":memory:")
    try:
        conexion.executescript(esquema)
        conexion.execute("PRAGMA foreign_keys = ON")
        # Guardamos primero las tablas de las que dependen las demás.
        categorias = []
        for id_categoria, categoria in enumerate(CATEGORIAS, 1):
            categorias.append((id_categoria, categoria[0]))
        conexion.executemany(
            "INSERT INTO categorias (id_categoria, nombre) VALUES (?, ?)",
            categorias,
        )
        proveedores = []
        for i in range(1, 31):
            ciudad, provincia = random.choice(LOCALIDADES)
            nombre = f"{faker.company()} {i:02d}"
            direccion = f"{faker.street_name()} {random.randint(1, 150)}"
            proveedores.append((i, nombre, direccion, ciudad, provincia))
        conexion.executemany(
            "INSERT INTO proveedores (id_proveedor, nombre, direccion, ciudad, provincia) VALUES (?, ?, ?, ?, ?)",
            proveedores,
        )
        piezas = []
        for i in range(1, 101):
            id_categoria = (i - 1) % len(CATEGORIAS) + 1
            categoria, minimo, maximo = CATEGORIAS[id_categoria - 1]
            precio = random.randint(minimo, maximo) / 100
            color = random.choice(["Negro", "Blanco", "Azul", "Rojo"])
            piezas.append((i, f"{categoria} {i:03d}", color, precio, id_categoria))
        conexion.executemany(
            "INSERT INTO piezas (id_pieza, nombre, color, precio, id_categoria) VALUES (?, ?, ?, ?, ?)",
            piezas,
        )
        # Las primeras 15 piezas tienen un solo proveedor.
        proveedores_por_pieza = {}
        pares = []
        for id_pieza in range(1, 101):
            cantidad_proveedores = 1
            if id_pieza > 15:
                cantidad_proveedores = random.randint(2, 4)
            ids = random.sample(range(1, 31), cantidad_proveedores)
            proveedores_por_pieza[id_pieza] = ids
            for id_proveedor in ids:
                pares.append((id_pieza, id_proveedor))
        while len(pares) < 3000:
            pieza = random.randint(1, 100)
            pares.append((pieza, random.choice(proveedores_por_pieza[pieza])))

        suministros = []
        usados = set()
        for i, (pieza, proveedor) in enumerate(pares, 1):
            if i % 2 == 1:
                inicio = date(2025, 1, 1)
                fin = date(2025, 12, 31)
            else:
                inicio = date(2026, 1, 1)
                fin = date(2026, 11, 30)
            while True:
                fecha = inicio + timedelta(days=random.randint(0, (fin - inicio).days))
                clave = (proveedor, pieza, fecha)
                if clave not in usados:
                    usados.add(clave)
                    break
            suministros.append((i, proveedor, pieza, fecha.isoformat(), random.randint(1, 250)))
        conexion.executemany(
            "INSERT INTO suministros (id_suministro, id_proveedor, id_pieza, fecha, cantidad) VALUES (?, ?, ?, ?, ?)",
            suministros,
        )
        if conexion.execute("PRAGMA foreign_key_check").fetchone():
            raise ValueError("Hay claves foráneas inválidas en los datos")
        conexion.commit()
        archivo = sqlite3.connect(destino)
        try:
            conexion.backup(archivo)
        finally:
            archivo.close()
    finally:
        conexion.close()

    print("data/shoppy.db: 6 categorías, 30 proveedores, 100 piezas, 3000 suministros")


if __name__ == "__main__":
    generar()
