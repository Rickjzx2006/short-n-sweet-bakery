# 🧁 Short N’ Sweet Bakery — Plataforma Web de Repostería Artesanal

Proyecto desarrollado para la asignatura de **Diseño Web**, Escuela de Informática, **Universidad APEC (UNAPEC)**.

🌐 **Sitio web en vivo (GitHub Pages):** [https://rickjzx2006.github.io/short-n-sweet-bakery/](https://rickjzx2006.github.io/short-n-sweet-bakery/)

**Grupo No. 01:**
* Anna Kunhardt (A00121849)
* Darwin Rodriguez (A00123457)
* Merdrys Dickson (A00122032)
* Ricardo Jiménez (A00121883)
* Samuel Perez (A00121974)

---

## 📋 Descripción del Proyecto

**Short N’ Sweet Bakery** es una plataforma web de comercio electrónico moderna, dinámica y responsiva para una repostería artesanal. El sistema resuelve la necesidad comercial de presentar un catálogo interactivo con precios fijos en moneda local (**RD$**), disponibilidad en tiempo real, carrito de compras dinámico, seguimiento de órdenes y captura estructurada de pedidos con logística enfocada en **Pick up (Retiro en tienda)** para la Fase 1 y **Shipping (Envío a domicilio)** para la Fase 2.

El desarrollo está construido exclusivamente con estándares web nativos: **HTML5 semántico**, **CSS3 (Flexbox y CSS Grid)** y **JavaScript ES6+ vanilla**, sin dependencias pesadas de frameworks externos, acompañado del modelo relacional en SQL (`schema.sql`).

---

## 📁 Estructura del Proyecto

```text
short-n-sweet-bakery/
│
├── index.html              # Archivo principal con estructura semántica HTML5
├── README.md               # Guía técnica, manual de usuario y despliegue
├── schema.sql              # Script de base de datos relacional (MySQL / MariaDB / phpMyAdmin)
│
├── css/
│   └── styles.css          # Hoja de estilos CSS3 (Variables, Grid, Flexbox, Mobile-First, Print)
│
└── js/
    ├── products.js         # Base de datos centralizada de postres (Cheesecakes, Rolls, Cookies, Flan)
    ├── cart.js             # Lógica del Carrito de Compras, cálculos de ITBIS/Totales y localStorage
    └── app.js              # Búsqueda, validaciones RegEx, pagos, seguimiento de pedidos y cancelación
```

---

## 🚀 Módulos Funcionales Implementados

| Módulo | Requerimiento | Descripción |
| :--- | :--- | :--- |
| **Módulo 1: Header & Navegación** | RF-1.1 al RF-1.6 | Cabecera persistente (*sticky*), logotipo oficial, buscador interactivo en vivo, atajos a las 4 categorías, acceso a **Mis Pedidos** y botón de carrito con contador dinámico animado. |
| **Módulo 2: Catálogo & Fichas** | RF-2.1 al RF-2.4 | Hero promocional, filtrado por categorías, fichas con foto HD, vista rápida, precio explícito (RD$), estado de disponibilidad (`Disponible`, `Bajo Pedido`, `Agotado`) y botón "Añadir al carrito" sin recargar la página. |
| **Módulo 3: Carrito de Compras** | RF-3.1 al RF-3.5 | Panel lateral *off-canvas*, desglose de artículos, controles de cantidad (`+`/`-`), eliminación, cálculo en tiempo real de Subtotal, ITBIS (18%), envío y Total a pagar, con persistencia en `localStorage`. |
| **Módulo 4: Checkout y Pagos** | RF-4.1 al RF-4.4 | Formulario estructurado con validaciones **RegEx** y soporte para **3 métodos de pago**: Tarjeta de crédito/débito (Visa/MasterCard/Amex), Efectivo al recibir, y Transferencia bancaria con referencia y carga de comprobante (imagen/PDF). |
| **Módulo 5: Logística Pick up / Shipping** | RF-5.1 al RF-5.3 | Selector de entrega. **Pick up** muestra la dirección en Piantini, horarios y franja de retiro; **Shipping** habilita los campos de dirección obligatorios y suma el costo de envío (`RD$ 175.00`). |
| **Módulo 6: Secciones de Confianza** | RF-6.1 al RF-6.5 | Secciones dedicadas: *Sobre Nosotros*, *Ubicación* con mapa integrado, *Preguntas Frecuentes (FAQ)*, *Reseñas de Clientes* con publicación en vivo, y contacto directo por WhatsApp. |
| **Módulo 7: Comprobante, Seguimiento y Cancelación** | Stakeholders 1 & 4 | Recibo oficial con código `#SNS-XXXXXX` e impresión limpia (`@media print`). En **Mis Pedidos** incluye barra de progreso de **4 etapas** en tiempo real (*Recibido ➔ Preparando ➔ Listo/En camino ➔ Entregado*), botón `Avanzar etapa →` para pruebas, vista de detalle y cancelación con motivo registrado. |

---

## 🗄️ Base de Datos Relacional (`schema.sql`)

El archivo `schema.sql` implementa las **8 tablas normalizadas** del Anexo B (Documento de Visión v1.0): `CATEGORIA`, `PRODUCTO`, `CLIENTE`, `PEDIDO`, `DETALLE_PEDIDO`, `PAGO`, `ENTREGA` y `OPINION`, junto con datos semilla y 3 vistas de negocio (`v_comandas_cocina`, `v_despacho_mostrador` y `v_reporte_ventas`).

Para consultarla en MySQL / MariaDB o phpMyAdmin:
1. Importe `schema.sql` en phpMyAdmin o ejecútelo en MySQL Workbench.
2. Seleccione `short_n_sweet_bakery` y ejecute consultas como `SELECT * FROM v_comandas_cocina;` o `SELECT * FROM v_reporte_ventas;`.

---

## 🛠️ Cómo Modificar y Mantener el Catálogo

Toda la información del menú se encuentra desacoplada en `js/products.js`. Para agregar un nuevo postre o actualizar precios:

1. Abra `js/products.js` en su editor.
2. Añada o edite un objeto dentro del arreglo `PRODUCTS_DATA`:

```javascript
{
  id: "chk-05",
  name: "Oreo Dream Cheesecake",
  category: "cheesecakes",    // 'cheesecakes', 'rolls', 'cookies' o 'flan'
  price: 1150,                // Precio fijo en RD$
  availability: "Disponible", // 'Disponible', 'Bajo Pedido' o 'Agotado'
  image: "https://url-de-la-imagen.jpg",
  description: "Cheesecake cremoso con trozos de galleta Oreo.",
  portions: "8-10 porciones",
  ingredients: "Queso crema, galletas Oreo, crema de leche.",
  badge: "Nuevo",
  rating: 5.0,
  reviewCount: 12
}
```

3. Guarde el archivo y actualice el repositorio.

---

## 🌐 Instrucciones de Despliegue (Hosting)

El proyecto consta únicamente de archivos estáticos, compatible con cualquier servidor HTTP/HTTPS:

* **GitHub Pages:** En **Settings ➔ Pages**, seleccione la rama `main` y la carpeta `/ (root)`.
* **Vercel / Netlify:** Conecte el repositorio o arrastre la carpeta raíz del proyecto (no requiere comando de build).
* **Servidor Apache / Nginx / cPanel:** Suba los archivos vía FTP/SFTP a `public_html/` con certificado SSL/TLS activo.

---

## 💻 Manual de Uso Rápido para el Usuario

1. **Explorar:** Navegue por la página principal o use las categorías y el buscador para encontrar Cheesecakes, Rolls, Cookies o Flan.
2. **Agregar al Carrito:** Seleccione sus postres y ajuste cantidades en el panel lateral del carrito.
3. **Completar Pedido:** Presione *"Proceder al Checkout"*, complete sus datos, elija **Pick up** o **Shipping** y seleccione pago por **Tarjeta**, **Efectivo** o **Transferencia**.
4. **Dar Seguimiento:** Abra **"Mis Pedidos"** en la barra superior para ver el transcurso del pedido en tiempo real, consultar el recibo o cancelarlo mientras siga en preparación.
