# Procesadores RISC-V RV32I en SystemVerilog

Este proyecto contiene la implementación de dos procesadores RISC-V RV32I completamente funcionales en SystemVerilog:

1. **Procesador Monociclo**: Ejecuta cada instrucción en un ciclo de reloj
2. **Procesador Segmentado**: Implementa pipeline de 5 etapas para mejor throughput

## Estructura del Proyecto

```
riscv32i_processors/
├── monociclo/           # Procesador monociclo
│   ├── defines.sv       # Definiciones y macros
│   ├── alu.sv           # Unidad aritmética lógica
│   ├── register_file.sv # Banco de registros
│   ├── control_unit.sv  # Unidad de control
│   ├── imm_generator.sv # Generador de inmediatos
│   ├── instruction_memory.sv
│   ├── data_memory.sv
│   └── rv32i_monociclo.sv # Módulo principal
├── segmentado/          # Procesador segmentado
│   ├── defines.sv
│   ├── alu_pipe.sv
│   ├── register_file_pipe.sv
│   ├── control_unit_pipe.sv
│   ├── imm_generator_pipe.sv
│   ├── instruction_memory_pipe.sv
│   ├── data_memory_pipe.sv
│   └── rv32i_segmentado.sv # Módulo principal
└── testbenches/         # Bancos de prueba
    ├── tb_rv32i_monociclo.sv
    └── tb_rv32i_segmentado.sv
```

## Características Implementadas

### Instrucciones Soportadas

- **Tipo U** (LUI, AUIPC): Carga de inmediatos a registros
- **Tipo J** (JAL): Saltos con enlace
- **Tipo I** (JALR, LOAD, ARITH_IMM): Instrucciones inmediatas
- **Tipo B** (BEQ, BNE, BLT, BGE, BLTU, BGEU): Saltos condicionales
- **Tipo S** (STORE): Almacenamiento en memoria
- **Tipo R** (ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU): Operaciones aritméticas

### Operaciones ALU

- **Aritmética**: ADD, SUB
- **Lógica**: AND, OR, XOR
- **Desplazamiento**: SLL, SRL, SRA
- **Comparación**: SLT, SLTU

### Memorias

- **Instruction Memory**: 1 KB (256 instrucciones de 32 bits)
- **Data Memory**: 4 KB (1024 palabras de 32 bits)
- **Register File**: 32 registros de 32 bits (x0-x31)

## Procesador Monociclo

Ejecuta todas las operaciones en un único ciclo de reloj:

```
Ciclo 1: Fetch -> Decode -> Execute -> Memory -> Write-back
Ciclo 2: Fetch -> Decode -> Execute -> Memory -> Write-back
```

### Ventajas
- Implementación simple
- No hay hazards de data ni control
- Uso de memoria predecible

### Desventajas
- Período de reloj largo (limitado por la etapa más lenta)
- Baja throughput (1 instrucción por ciclo en el mejor caso)

## Procesador Segmentado (Pipeline)

Implementa un pipeline de 5 etapas clásico:

```
┌─────────────────────────────────────────────┐
│ Ciclo → │ IF │ ID │ EX │ MEM│ WB │
├─────────────────────────────────────────────┤
│ Instr 1 │    │    │    │    │    │
│ Instr 2 │    │    │    │    │    │
│ Instr 3 │    │    │    │    │    │
│ Instr 4 │    │    │    │    │    │
│ Instr 5 │    │    │    │    │    │
└─────────────────────────────────────────────┘
```

### Etapas

1. **Fetch (IF)**: Lectura de instrucción desde memoria
2. **Decode (ID)**: Decodificación y lectura de registros
3. **Execute (EX)**: Operación ALU
4. **Memory (MEM)**: Lectura/escritura de datos
5. **Write-back (WB)**: Escritura en registros

### Ventajas
- Período de reloj corto
- Mayor throughput (hasta 1 instrucción por ciclo después del llenado)
- Mejor utilización del hardware

### Desventajas
- Hazards de data y control
- Complejidad en la implementación
- Posible necesidad de forwarding y stalling

## Compilación y Simulación

### Con Vivado/Quartus:
1. Crear nuevo proyecto
2. Agregar los archivos .sv
3. Compilar y simular

### Con Icarus Verilog:
```bash
cd monociclo
iverilog -o monociclo.vvp tb_rv32i_monociclo.sv rv32i_monociclo.sv \
    alu.sv register_file.sv control_unit.sv imm_generator.sv \
    instruction_memory.sv data_memory.sv
vvp monociclo.vvp
```

### Con ModelSim:
```bash
vlib work
vmap work work
vlog monociclo/*.sv
vsim -do "run 1000ns; quit" tb_rv32i_monociclo
```

## Visualización con GTKWave

Para ver las formas de onda generadas:
```bash
gtkwave monociclo_dump.vcd &
gtkwave segmentado_dump.vcd &
```

## Detalles de Implementación

### Banco de Registros
- 32 registros de 32 bits
- x0 siempre es 0 (hardwired)
- Lectura asincrónica
- Escritura sincrónica en flanco positivo

### Unidad de Control
Decodifica el opcode, funct3 y funct7 para generar:
- Selección de operación ALU
- Señales de lectura/escritura de memoria
- Control de multiplexores
- Tipo de branch (si corresponde)

### ALU
Implementa 10 operaciones:
- 2 operandos de entrada de 32 bits
- 4 bits de selección de operación
- Resultado de 32 bits
- Flags: zero, less_than, less_than_unsigned

### Generador de Inmediatos
Extrae y extiende en signo los inmediatos según el tipo de instrucción:
- Inmediatos I: bits [31:20]
- Inmediatos S: bits [31:25] + bits [11:7]
- Inmediatos B: bits [31] + bits [7] + bits [30:25] + bits [11:8]
- Inmediatos J: bits [31] + bits [19:12] + bits [20] + bits [30:21]
- Inmediatos U: bits [31:12]

## Ejemplo de Programa

El programa ejemplo en instrucción memory suma dos números:

```
addi x1, x0, 5   # x1 = 5
addi x2, x0, 3   # x2 = 3
add x3, x1, x2   # x3 = 8
beq x3, x0, 20   # Si x3==0, salta 20 bytes
csrw 0, x0       # Pausa
```

## Mejoras Futuras

1. **Hazards de Data**: Implementar forwarding
2. **Hazards de Control**: Branch prediction
3. **Excepciones**: Manejo de interrupciones
4. **Cache**: Memoria caché L1
5. **Debugging**: Debug module (DM)
6. **Extensiones**: Soporte para RV32M, RV32F

## Autor

Generado como referencia para educación en arquitectura de procesadores.

## Referencias

- RISC-V ISA Manual: https://riscv.org/technical/specifications/
- RISC-V Unprivileged ISA Spec v20191213
- Computer Architecture: A Quantitative Approach (Patterson & Hennessy)
