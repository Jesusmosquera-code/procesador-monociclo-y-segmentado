# Módulo VGA para Procesador RV32I

## Descripción General

El módulo VGA proporciona una interfaz de video para visualizar el estado y la ejecución del procesador RISC-V RV32I en una pantalla estándar VGA (640x480 @ 60Hz).

## Estructura de Módulos

```
vga/
├── vga_sync_generator.sv        # Generador de sincronización VGA
├── character_generator.sv        # Generador de caracteres bitmap 8x8
├── video_memory.sv               # Memoria de video (80x60 caracteres)
├── vga_controller.sv             # Controlador VGA principal
├── processor_vga_adapter.sv      # Adaptador procesador-VGA
├── clock_divider_vga.sv          # Divisor de frecuencia
└── vga_defines.sv                # Definiciones VGA
```

## Módulos Detallados

### 1. vga_sync_generator.sv

Genera las señales de sincronización VGA estándar para resolución 640x480 @ 60Hz.

**Parámetros:**
- H_VISIBLE: 640 píxeles
- H_FRONT: Pórtico frontal horizontal (16 píxeles)
- H_SYNC: Pulso de sincronización horizontal (96 píxeles)
- H_BACK: Pórtico posterior (48 píxeles)
- Total: 800 píxeles horizontales

- V_VISIBLE: 480 líneas
- V_FRONT: Pórtico frontal vertical (10 líneas)
- V_SYNC: Pulso de sincronización vertical (2 líneas)
- V_BACK: Pórtico posterior (33 líneas)
- Total: 525 líneas verticales

**Entradas:**
- `clk`: Reloj de 25.175 MHz
- `rst`: Reset asincrónico

**Salidas:**
- `hcount[9:0]`: Contador horizontal (0-799)
- `vcount[9:0]`: Contador vertical (0-524)
- `hsync`: Sincronización horizontal (activa baja)
- `vsync`: Sincronización vertical (activa baja)
- `pixel_valid`: Indica píxel dentro del área visible

### 2. character_generator.sv

ROM de fuente para caracteres ASCII 8x8. Cada carácter ocupa 8 bytes (una fila por byte).

**Entradas:**
- `char_code[7:0]`: Código ASCII (0-127)
- `row[2:0]`: Fila dentro del carácter (0-7)
- `col[2:0]`: Columna dentro del carácter (0-7)

**Salidas:**
- `pixel`: Píxel del carácter (1 = encendido, 0 = apagado)

**Caracteres Incluidos:**
- Espacio (32)
- Dígitos (48-57): '0'-'9'
- Letras mayúsculas (65-90): 'A'-'Z'
- Caracteres especiales

### 3. video_memory.sv

Memoria dual-puerto para almacenar caracteres y colores de la pantalla.
- Capacidad: 80x60 = 4800 caracteres
- Modo de lectura: Asincrónico
- Modo de escritura: Sincrónico

**Puertos de Lectura (para display):**
- `read_addr[11:0]`: Dirección de lectura
- `char_out[7:0]`: Código ASCII
- `color_out[3:0]`: Color (4 bits RGB: R G B bit-repetido)

**Puertos de Escritura (desde procesador):**
- `write_en`: Habilitación de escritura
- `write_addr[11:0]`: Dirección de escritura
- `write_char[7:0]`: Carácter a escribir
- `write_color[3:0]`: Color a escribir

### 4. vga_controller.sv

Controlador VGA principal que integra sincronización, memoria de video y generador de caracteres.

**Características:**
- Genera señales RGB en tiempo real
- Convierte coordenadas de píxel a dirección de carácter
- Modo texto: 80x60 caracteres
- Cada carácter: 8x8 píxeles
- Resolución: 640x480 píxeles

**Entradas:**
- `clk_vga`: Reloj de 25.175 MHz
- `clk_sys`: Reloj del sistema
- `rst`: Reset
- Puertos de escritura de video

**Salidas:**
- `hsync`, `vsync`: Sincronización
- `red[3:0]`, `green[3:0]`, `blue[3:0]`: Componentes de color

### 5. processor_vga_adapter.sv

Adaptador que conecta el procesador RV32I con el módulo VGA. Muestra:
- Program Counter (PC) en hexadecimal
- Instrucción actual
- Resultado ALU
- Valores de registros

**Entradas:**
- `clk_vga`, `clk_sys`: Relojes
- `rst`: Reset
- `processor_pc[31:0]`: PC del procesador
- `processor_instruction[31:0]`: Instrucción actual
- `processor_alu_result[31:0]`: Resultado de ALU
- `processor_regs[31:0]`: Array de registros

**Salidas:**
- Señales VGA (hsync, vsync, red, green, blue)

### 6. clock_divider_vga.sv

Divisor de frecuencia para generar el reloj VGA de 25.175 MHz a partir de 100 MHz.

**Relación de división:** 4:1 (100 MHz → 25 MHz)

## Formato de Color

El módulo soporta colores en formato 4-bit (12 bits totales, 4 por componente):

```
RRRRGGGGBBBB

Colores estándar:
0000 0000 0000 = Negro
1111 0000 0000 = Rojo brillante
0000 1111 0000 = Verde brillante
0000 0000 1111 = Azul brillante
1111 1111 1111 = Blanco
1111 1111 0000 = Amarillo
1111 0000 1111 = Magenta
0000 1111 1111 = Cian
```

## Esquema de Direccionamiento de Video Memory

```
Dirección = (Línea × 80) + Columna

Ejemplos:
Línea 0, Columna 0  → Dirección 0
Línea 0, Columna 79 → Dirección 79
Línea 1, Columna 0  → Dirección 80
Línea 59, Columna 79→ Dirección 4799
```

## Línea de Tiempo VGA

Para una línea de píxeles:
- 0-639: Área visible (640 píxeles)
- 640-655: Pórtico frontal (16 píxeles)
- 656-751: Sincronización (96 píxeles)
- 752-799: Pórtico posterior (48 píxeles)
Total: 800 píxeles

Para una pantalla completa:
- 0-479: Área visible (480 líneas)
- 480-489: Pórtico frontal (10 líneas)
- 490-491: Sincronización (2 líneas)
- 492-524: Pórtico posterior (33 líneas)
Total: 525 líneas

Período de actualización: 525 × 800 × 40 ns = 16.67 ms ≈ 60 Hz

## Uso

### Instanciación Básica

```systemverilog
processor_vga_adapter vga (
    .clk_vga(clk_vga_25MHz),
    .clk_sys(clk_100MHz),
    .rst(rst),
    .processor_pc(rv32i.pc),
    .processor_instruction(rv32i.instruction),
    .processor_alu_result(rv32i.alu_result),
    .processor_regs(rv32i.registers),
    .hsync(hsync),
    .vsync(vsync),
    .red(red),
    .green(green),
    .blue(blue)
);
```

### Integración con Procesador

```systemverilog
// Generar reloj VGA desde reloj del sistema
clock_divider_vga clk_div (
    .clk_in(clk_100MHz),
    .rst(rst),
    .clk_out(clk_vga)
);

// Conectar procesador a VGA
processor_vga_adapter adapter (
    .clk_vga(clk_vga),
    .clk_sys(clk_100MHz),
    .rst(rst),
    .processor_pc(processor.pc),
    .processor_instruction(processor.instruction),
    .processor_alu_result(processor.alu_result),
    .processor_regs(processor.registers),
    .hsync(hsync),
    .vsync(vsync),
    .red(red),
    .green(green),
    .blue(blue)
);
```

## Requerimientos de Hardware

- **Reloj:** 100 MHz de entrada (se divide a 25 MHz para VGA)
- **Pines VGA:** 5 (HSYNC, VSYNC, R, G, B)
- **Memoria:** ~40 KB (video_memory + character_generator ROM)
- **LUTs aproximados:** 2000-3000 (dependiendo de síntesis)

## Simulación

Para simular el módulo VGA:

```bash
iverilog -o vga_sim tb_vga_controller.sv vga_controller.sv \
    vga_sync_generator.sv character_generator.sv video_memory.sv \
    processor_vga_adapter.sv clock_divider_vga.sv

vvp vga_sim

# Ver formas de onda
gtkwave vga_dump.vcd
```

## Mejoras Futuras

1. **Más caracteres:** Ampliar ROM de fuentes a 256 caracteres
2. **Modo gráfico:** Soporte para gráficos de 16 colores
3. **Buffer doble:** Evitar parpadeos
4. **Resoluciones múltiples:** 800x600, 1024x768
5. **Cursor:** Indicador de posición de texto
6. **Scroll:** Desplazamiento de contenido
7. **Atributos de texto:** Negrita, subrayado, inverso

## Referencias

- VESA VGA Standard: 640x480 @ 60Hz
- Timing: 25.175 MHz pixel clock
- https://en.wikipedia.org/wiki/Graphics_array
