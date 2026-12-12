# Efficient Sort — Nim

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort.html) en **Nim**, usando **Nimble** como gestor de paquetes y **unittest** (biblioteca estándar) como framework de pruebas unitarias.

**ES:** Cuatro ordenamientos por comparación —Quick, Merge, Heap y árbol rojo-negro LLRB— construidos manualmente sobre `seq[int]` y un nodo propio de árbol; la suite verifica además las invariantes del heap y del árbol mediante una superficie mínima de inspección declarada en el contrato.

**EN:** Four comparison sorts —Quick, Merge, Heap, and LLRB red-black tree— built manually over `seq[int]` plus an own tree node; the suite also verifies the heap and tree invariants through a minimal inspection surface declared in the contract.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`src/efficient_sort.nim`](src/efficient_sort.nim) | Módulo `efficient_sort`: los cuatro ordenamientos, el nodo `RedBlackNode`, el contenedor `RbTree` y la superficie de prueba. / `efficient_sort` module: the four sorts, `RedBlackNode`, the `RbTree` container, and the test surface. |
| [`tests/efficient_sort_tests.nim`](tests/efficient_sort_tests.nim) | Suite `unittest` con seis suites lógicas: cuatro de ordenamiento y propiedad, una de invariantes de heap y una de invariantes rojo-negro. / `unittest` suite with six logical suites: four for sorting and ownership, one for heap invariants, one for red-black invariants. |
| [`tests/config.nims`](tests/config.nims) | Añade `src/` al `--path` para resolver `import efficient_sort`. / Adds `src/` to `--path` so `import efficient_sort` resolves. |
| [`efficient_sort.nimble`](efficient_sort.nimble) | Manifiesto de Nimble: paquete, `srcDir = "src"` y tarea `test`. / Nimble manifest: package, `srcDir = "src"`, and the `test` task. |
| [`.gitignore`](.gitignore) | Ignora los binarios generados por la compilación. / Ignores generated compilation binaries. |

**Estructura de directorios real / Actual directory tree:**

```text
efficient_sort/
├── efficient_sort.nimble            # Manifiesto de Nimble / Nimble manifest
├── .gitignore                       # Binarios ignorados / Ignored binaries
├── README.md
├── src/
│   └── efficient_sort.nim           # 4 ordenamientos + nodo y superficie de prueba
└── tests/
    ├── config.nims                  # --path a src/ / path to src/
    └── efficient_sort_tests.nim     # 6 suites, 56 tests / 6 suites, 56 tests
```

**Nota de desviación / Deviation note:** La especificación espera `test/efficient_sort_test.ext` y `test/run_tests.ext`; esta implementación usa `tests/efficient_sort_tests.nim` y el runner de Nimble, siguiendo la convención idiomática de Nim y de las bases del lenguaje. / The specification expects `test/efficient_sort_test.ext` and `test/run_tests.ext`; this implementation uses `tests/efficient_sort_tests.nim` and the Nimble runner, following Nim's idiomatic convention and that of the language bases.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El paquete se creó a mano con el layout `src/` + `tests/` de las bases del lenguaje, sin generadores ni dependencias externas: solo la biblioteca estándar (`unittest`, y `std/[algorithm, tables]` en la suite). Los cuatro algoritmos, sus comparaciones, las rotaciones y los nodos del árbol son código propio; `std/algorithm.sort` no se usa en `src/` y en la suite solo sirve de contra-verificación de frecuencias.

**EN:** The package was created by hand with the `src/` + `tests/` layout of the language bases, with no generators or external dependencies: standard library only (`unittest`, plus `std/[algorithm, tables]` in the suite). The four algorithms, their comparisons, the rotations, and the tree nodes are own code; `std/algorithm.sort` is not used in `src/` and only cross-checks frequencies in the suite.

**ES:** `src/efficient_sort.nim` declara el contrato en la cabecera del módulo: entrada ausente → ausencia; entrada vacía → secuencia vacía presente; sin excepciones de validación. Los procedimientos públicos de dominio son cuatro (`quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort`); el resto de símbolos exportados forman la superficie de prueba que autoriza la especificación (Vía B), porque un módulo de test separado no ve los símbolos privados de Nim.

**EN:** `src/efficient_sort.nim` states the contract in the module header: absent input → absence; empty input → present empty sequence; no validation exceptions. The public domain procedures are four (`quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort`); the remaining exported symbols form the test surface the specification authorises (Path B), because a separate test module cannot see Nim's private symbols.

---

## 📄 Configuración clave / Key Configuration

### `efficient_sort.nimble` — Manifiesto / Manifest

**ES:** Declara el paquete, el directorio fuente y la tarea que ejecuta la suite.

**EN:** Declares the package, the source directory, and the task that runs the suite.

```nim
version       = "0.1.0"
author        = "yorche3"
description   = "Comparison sorting (quick, merge, heap) and red-black tree sort"
license       = "MIT"
srcDir        = "src"

requires "nim >= 2.2.10"

task test, "Run the unit tests":
    exec "nim c -r tests/efficient_sort_tests.nim"
```

### `tests/config.nims` — Resolución del módulo / Module resolution

**ES:** La suite vive en `tests/` y el módulo en `src/`; este archivo añade el directorio fuente a la ruta de búsqueda, de modo que `import efficient_sort` funciona con `nim c -r tests/efficient_sort_tests.nim` sin banderas extra.

**EN:** The suite lives in `tests/` and the module in `src/`; this file adds the source directory to the search path, so `import efficient_sort` works with `nim c -r tests/efficient_sort_tests.nim` and no extra flags.

```nim
switch("path", "$projectDir/../src")
```

### `.gitignore`

**ES:** Excluye los binarios que produce la compilación: `tests/efficient_sort_tests` y `src/efficient_sort.out`.

**EN:** Excludes the binaries produced by compilation: `tests/efficient_sort_tests` and `src/efficient_sort.out`.

---

## 🚀 Compilación y ejecución / Build & Run

### Requisitos / Requirements

**ES:** Nim 2.2.10 o superior y Nimble. Comprobación real:

**EN:** Nim 2.2.10 or later and Nimble. Real check:

```bash
nim --version
nimble --version
```

### Verificación estática / Static check

**ES:** Nim incluye el verificador semántico en el compilador: `nim check` analiza el módulo sin generar binario y reporta errores y avisos.

**EN:** Nim ships the semantic checker inside the compiler: `nim check` analyses the module without producing a binary and reports errors and warnings.

```bash
cd nim/core/algorithms/efficient_sort
nim check src/efficient_sort.nim
```

**Salida real / Actual output** (ruta del directorio personal abreviada como `~` y espacios finales recortados / home directory path abbreviated as `~`, trailing whitespace trimmed):

```text
Hint: used config file '~/.choosenim/toolchains/nim-2.2.10/config/nim.cfg' [Conf]
Hint: used config file '~/.choosenim/toolchains/nim-2.2.10/config/config.nims' [Conf]
......................................................................
Hint:
29645 lines; 0.104s; 30.965MiB peakmem; proj: ~/programming_languages/nim/core/algorithms/efficient_sort/src/efficient_sort.nim; out: unknownOutput [SuccessX]
```

### Ejecutar las pruebas / Run tests

```bash
cd nim/core/algorithms/efficient_sort
nimble test
```

**ES:** `nimble test` ejecuta exactamente la tarea del manifiesto: `nim c -r tests/efficient_sort_tests.nim`. La alternativa sin Nimble es el mismo comando.

**EN:** `nimble test` runs exactly the manifest task: `nim c -r tests/efficient_sort_tests.nim`. The alternative without Nimble is the same command.

```bash
nim c -r tests/efficient_sort_tests.nim
```

**Salida real / Actual output** (ruta del directorio personal abreviada como `~` y espacios finales recortados / home directory path abbreviated as `~`, trailing whitespace trimmed):

```text
Hint: used config file '~/.choosenim/toolchains/nim-2.2.10/config/nim.cfg' [Conf]
Hint: used config file '~/.choosenim/toolchains/nim-2.2.10/config/config.nims' [Conf]
Hint: used config file '~/programming_languages/nim/core/algorithms/efficient_sort/tests/config.nims' [Conf]
Hint: mm: orc; threads: on; opt: none (DEBUG BUILD, `-d:release` generates faster code)
21242 lines; 0.016s; 20.051MiB peakmem; proj: ~/programming_languages/nim/core/algorithms/efficient_sort/tests/efficient_sort_tests.nim; out: ~/programming_languages/nim/core/algorithms/efficient_sort/tests/efficient_sort_tests [SuccessX]
Hint: ~/programming_languages/nim/core/algorithms/efficient_sort/tests/efficient_sort_tests [Exec]

[Suite] quickSort sorting and ownership
  [OK] quickSort should sort unordered sequence
  [OK] quickSort should sort sequence with duplicates
  [OK] quickSort should sort all equal
  [OK] quickSort should sort ascending
  [OK] quickSort should sort reverse-ordered sequence
  [OK] quickSort should sort odd and even sized sequences
  [OK] quickSort should sort sequence with negatives
  [OK] quickSort should sort two elements
  [OK] quickSort should sort repeated negatives
  [OK] quickSort should sort single element and empty
  [OK] quickSort should keep absent input distinct from [], [0] and [-1]

[Suite] mergeSort sorting and ownership
  [OK] mergeSort should sort unordered sequence
  [OK] mergeSort should sort sequence with duplicates
  [OK] mergeSort should sort all equal
  [OK] mergeSort should sort ascending
  [OK] mergeSort should sort reverse-ordered sequence
  [OK] mergeSort should sort odd and even sized sequences
  [OK] mergeSort should sort sequence with negatives
  [OK] mergeSort should sort two elements
  [OK] mergeSort should sort repeated negatives
  [OK] mergeSort should sort single element and empty
  [OK] mergeSort should keep absent input distinct from [], [0] and [-1]

[Suite] heapSort sorting and ownership
  [OK] heapSort should sort unordered sequence
  [OK] heapSort should sort sequence with duplicates
  [OK] heapSort should sort all equal
  [OK] heapSort should sort ascending
  [OK] heapSort should sort reverse-ordered sequence
  [OK] heapSort should sort odd and even sized sequences
  [OK] heapSort should sort sequence with negatives
  [OK] heapSort should sort two elements
  [OK] heapSort should sort repeated negatives
  [OK] heapSort should sort single element and empty
  [OK] heapSort should keep absent input distinct from [], [0] and [-1]

[Suite] redBlackTreeSort sorting and ownership
  [OK] redBlackTreeSort should sort unordered sequence
  [OK] redBlackTreeSort should sort sequence with duplicates
  [OK] redBlackTreeSort should sort all equal
  [OK] redBlackTreeSort should sort ascending
  [OK] redBlackTreeSort should sort reverse-ordered sequence
  [OK] redBlackTreeSort should sort odd and even sized sequences
  [OK] redBlackTreeSort should sort sequence with negatives
  [OK] redBlackTreeSort should sort two elements
  [OK] redBlackTreeSort should sort repeated negatives
  [OK] redBlackTreeSort should sort single element and empty
  [OK] redBlackTreeSort should keep absent input distinct from [], [0] and [-1]

[Suite] heap invariants
  [OK] heap should keep parent >= children after build and each extraction: even size
  [OK] heap should keep parent >= children after build and each extraction: size 4 (left child only)
  [OK] heap should keep parent >= children after build and each extraction: odd size
  [OK] heap should keep parent >= children after build and each extraction: negatives
  [OK] heap should keep parent >= children after build and each extraction: reverse
  [OK] siftDown should return nil for invalid calls

[Suite] red-black tree invariants
  [OK] tree should keep invariants after every insertion: [1, 2] (left rotation)
  [OK] tree should keep invariants after every insertion: [3, 1, 2] (combined rotations)
  [OK] tree should keep invariants after every insertion: [7..1] (reverse propagation)
  [OK] tree should keep invariants after every insertion: [3, 2, 1] (right rotation and colors)
  [OK] tree should keep invariants after every insertion: [2, 2, 1, 3, 2] (counts)
  [OK] tree should keep invariants after every insertion: [1..7] (propagation)
```

**ES:** 56 tests en total: 4 variantes de ordenamiento × 11 tests + 6 de invariantes de heap + 6 de invariantes rojo-negro. Los 10 casos de la tabla de la especificación viven dentro de los tests «should sort …» como varios `check`, y la ausencia tiene su propio test por variante. El acta de evidencia del sprint está en `docs/evidence/algorithms/efficient_sort/nim.md`.

**EN:** 56 tests in total: 4 sorting variants × 11 tests + 6 heap-invariant tests + 6 red-black-invariant tests. The 10 cases from the specification's table live inside the “should sort …” tests as several `check`s, and absence has its own test per variant. The sprint evidence record is at `docs/evidence/algorithms/efficient_sort/nim.md`.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quickSort(arr)` | `ref seq[int] → ref seq[int]` | $O(n \log n)$ promedio, $O(n^2)$ peor; pila $O(\log n)$ / average, worst; stack | Hoare con pivote en el índice central; **in-place**, devuelve la misma referencia. / Hoare with middle-index pivot; **in-place**, returns the same reference. |
| `mergeSort(arr)` | `ref seq[int] → ref seq[int]` | $O(n \log n)$ en todos los casos; $O(n)$ auxiliar / in all cases; auxiliary | Top-down con fusión manual; **nueva** secuencia y referencia; entrada intacta; estable. / Top-down with manual merge; **new** sequence and reference; input untouched; stable. |
| `heapSort(arr)` | `ref seq[int] → ref seq[int]` | $O(n \log n)$ peor; $O(1)$ auxiliar / worst; auxiliary | Max-heap plano sobre la secuencia, `sift_down` iterativo, construcción bottom-up $O(n)$; **in-place**. / Flat max-heap over the sequence, iterative `sift_down`, $O(n)$ bottom-up build; **in-place**. |
| `redBlackTreeSort(arr)` | `ref seq[int] → ref seq[int]` | $O(n \log(d+1))$ construir + $\Theta(n)$ emitir; $O(n)$ memoria / build + emit; memory | LLRB 2-3 con contador por clave; **nueva** secuencia; in-order. / Counted LLRB 2-3; **new** sequence; in-order. |
| `heapBuild(arr)` | `ref seq[int] → ref seq[int]` | $O(n)$ | Superficie de prueba (Vía B): construye el heap sobre la secuencia recibida y devuelve la misma referencia. / Test surface (Path B): builds the heap over the received sequence and returns it. |
| `siftDown(arr, n, root)` | `ref seq[int], int, int → ref seq[int]` | $O(\log n)$ | Superficie de prueba: exige `0 <= root < n <= arr[].len`; si no, devuelve `nil` sin mutar. / Test surface: requires `0 <= root < n <= arr[].len`; otherwise returns `nil` without mutating. |
| `rbEmpty()`, `rbInsert(tree, value)`, `rbToSequence(tree)` | `→ RbTree` / `var RbTree, int → void` / `RbTree → seq[int]` | $O(1)$ / $O(\log(d+1))$ / $\Theta(n)$ | Superficie de prueba: árbol opaco, inserción completa que ennegrece la raíz y emisión in-order. / Test surface: opaque tree, completed insertion blackening the root, and in-order emission. |
| `rbRoot`, `rbKey`, `rbCount`, `rbIsRed`, `rbLeft`, `rbRight` | nodo/árbol → valor / node/tree → value | $O(1)$ | Inspectores de solo lectura; `rbIsRed(nil)` es `false` y no lee campos. / Read-only inspectors; `rbIsRed(nil)` is `false` and reads no fields. |

**ES:** `quickSort` y `heapSort` ordenan la secuencia recibida y devuelven esa misma referencia, también para cero o un elemento. `mergeSort` y `redBlackTreeSort` reservan una referencia nueva con una secuencia propia y no tocan la entrada, tampoco para cero o un elemento. Copiar el contenedor basta: los valores son enteros, no objetos que deban clonarse.

**EN:** `quickSort` and `heapSort` sort the received sequence and return that same reference, including zero or one element. `mergeSort` and `redBlackTreeSort` allocate a new reference with its own sequence and leave the input untouched, also for zero or one element. Copying the container suffices: values are integers, not objects requiring cloning.

### Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** El pivote no conoce la posición final de nadie: solo separa. `partition` es de Hoare y mantiene tres zonas —izquierda con valores `<= pivot`, derecha con valores `>= pivot` y una zona pendiente entre `i` y `j`—. Los dos recorridos avanzan sobre valores ya colocados y, al encontrar uno fuera de su lado, lo intercambian; después ambos índices se mueven **también en igualdad**, así que los duplicados no detienen el proceso. La invariante es esa triple partición; la terminación se apoya en que cada intercambio consume dos posiciones pendientes y en que `i >= j` no deja zona pendiente. `partition` devuelve `j` con `low <= j < high`: una **frontera**, no la posición final del pivote.

**EN:** The pivot knows nobody's final position: it only separates. `partition` is Hoare's and keeps three zones —left with values `<= pivot`, right with values `>= pivot`, and a pending zone between `i` and `j`—. Both scans advance over already-placed values and swap an item found on the wrong side; then both indices move **even on equality**, so duplicates cannot stall the process. The invariant is that three-way split; termination rests on each swap consuming two pending positions and on `i >= j` leaving no pending zone. `partition` returns `j` with `low <= j < high`: a **boundary**, not the pivot's final position.

**ES:** Una partición cuesta $O(n)$. `quickSortHelper` **recurre solo la partición menor e itera la mayor**, de modo que la pila es $O(\log n)$ aunque el peor caso temporal siga siendo $O(n^2)$ con un pivote central determinista. Ejemplo razonado con `[2, 3, 1]`: el pivote es `arr[1] = 3`; el recorrido deja `[2, 1 | 3]` con frontera `j = 1`; se ordena `[2, 1]` y, al no haber fusión, todo lo izquierdo ya es `<=` todo lo derecho. La salida es `[1, 2, 3]`.

**EN:** One partition costs $O(n)$. `quickSortHelper` **recurses only on the smaller partition and iterates the larger**, so the stack is $O(\log n)$ even though the deterministic middle pivot still admits $O(n^2)$ worst-case time. Worked example with `[2, 3, 1]`: the pivot is `arr[1] = 3`; the scan leaves `[2, 1 | 3]` with boundary `j = 1`; `[2, 1]` is then sorted and, since no merge is needed, everything on the left is already `<=` everything on the right. The output is `[1, 2, 3]`.

### Merge Sort: ordenar antes de unir / Sort before joining

**ES:** Merge no adivina un pivote: divide por tamaño hasta piezas trivialmente ordenadas y resuelve **unir dos secuencias ya ordenadas**. Entre las dos cabezas, la menor es el mínimo pendiente global porque cada cabeza es el mínimo de su parte. La invariante de `merge` es que la salida escrita está ordenada y contiene exactamente los elementos consumidos; elegir la menor cabeza la conserva, y agotar ambas partes prueba orden y multiplicidad. La terminación viene de que cada nivel reduce el tamaño a la mitad. Preferir la cabeza izquierda en `left[i] <= right[j]` conserva el orden relativo de apariciones iguales: **estabilidad**.

**EN:** Merge guesses no pivot: it divides by size until pieces are trivially sorted and solves **joining two already sorted sequences**. Between the two heads, the smaller is the global remaining minimum because each head is its part's minimum. The `merge` invariant is that written output is ordered and contains exactly the consumed items; choosing the smaller head preserves it, and exhausting both parts proves order and multiplicity. Termination follows from halving the size at each level. Preferring the left head on `left[i] <= right[j]` preserves equal occurrences' relative order: **stability**.

**ES:** Cada nivel consume $O(n)$ y hay $O(\log n)$ niveles, siempre: $O(n \log n)$ en todos los casos, con buffer de fusión $O(n)$ y pila $O(\log n)$. Ejemplo con `[4, 1, 3, 2]`: se divide en `[4, 1]` y `[3, 2]`, que se convierten en `[1, 4]` y `[2, 3]`; la fusión elige `1`, `2`, `3`, `4`. La entrada original no cambia.

**EN:** Each level consumes $O(n)$ and there are $O(\log n)$ levels, always: $O(n \log n)$ in all cases, with an $O(n)$ merge buffer and $O(\log n)$ stack. Example with `[4, 1, 3, 2]`: it splits into `[4, 1]` and `[3, 2]`, which become `[1, 4]` and `[2, 3]`; merging chooses `1`, `2`, `3`, `4`. The original input is unchanged.

### Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** Una cola FIFO atiende por llegada; una cola de prioridad atiende por prioridad, y el heap es su base. Un max-heap solo exige `padre >= hijos`; por transitividad la raíz es un máximo global y los hermanos no tienen orden obligatorio. El árbol es **completo**, así que sus nodos se guardan implícitamente en la secuencia, con hijos `2i + 1` y `2i + 2` y sin objetos `Node`. `siftDownImpl` recibe subárboles hijos que ya son heaps: si el padre es menor que el **mayor** hijo, el intercambio arregla ese nivel y deja el posible defecto solo más abajo. La invariante de la extracción es «prefijo `[0, last)` es un heap, sufijo ordenado, todo valor del prefijo `<=` todo valor del sufijo»; la terminación es que `sift_down` desciende estrictamente hasta una hoja o un padre suficientemente grande.

**EN:** A FIFO queue serves by arrival; a priority queue serves by priority, and the heap is its base. A max-heap only requires `parent >= children`; by transitivity the root is a global maximum and siblings need no particular order. The tree is **complete**, so its nodes are stored implicitly in the sequence, with children `2i + 1` and `2i + 2` and no `Node` objects. `siftDownImpl` receives child subtrees that already are heaps: if the parent is smaller than the **larger** child, the swap repairs that level and leaves any defect only below. The extraction invariant is “prefix `[0, last)` is a heap, suffix sorted, every prefix value `<=` every suffix value”; termination follows because `sift_down` descends strictly until a leaf or a large enough parent.

**ES:** Construir de abajo arriba cuesta $O(n)$, no $n \log n$: cerca de la mitad de los nodos son hojas y la suma de costes por altura queda acotada. Cada extracción cuesta $O(\log n)$ y hay $O(n)$, de ahí $O(n \log n)$ con $O(1)$ auxiliar. Ejemplo con `[2, 1, 3]`: la construcción produce `[3, 1, 2]`; la primera extracción deja `[2, 1 | 3]` y la segunda `[1 | 2, 3]`. No se usa in-order: el heap `[3, 1, 2]` daría `1, 3, 2`.

**EN:** Building bottom-up costs $O(n)$, not $n \log n$: roughly half the nodes are leaves and the height-weighted sum is bounded. Each extraction costs $O(\log n)$ and there are $O(n)$, hence $O(n \log n)$ with $O(1)$ auxiliary. Example with `[2, 1, 3]`: the build yields `[3, 1, 2]`; the first extraction leaves `[2, 1 | 3]` and the second `[1 | 2, 3]`. In-order is not used: heap `[3, 1, 2]` would give `1, 3, 2`.

### Rojo-negro LLRB: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** Un ABB impone orden entre subárboles, pero una entrada creciente puede convertirlo en una cadena. El rojo-negro añade reglas que acotan la altura: raíz negra, ningún rojo con hijo rojo, igual altura negra en todos los caminos y, en LLRB 2-3, ningún enlace rojo inclinado a la derecha al terminar la inserción. Un enlace rojo izquierdo representa un nodo lógico de dos claves, como en un árbol 2-3. `insertNode` inserta rojo —conservando la altura negra— y repara en orden con tres reglas: rotar a la izquierda un enlace derecho rojo, rotar a la derecha dos rojos izquierdos seguidos y cambiar colores para dividir un nodo lógico temporal de tres claves. Las rotaciones preservan el orden porque la secuencia in-order no cambia; el contador `count` viaja con la clave. `redBlackTreeSort` y `rbInsert` ennegrecen la raíz tras **cada** inserción completa.

**EN:** A BST orders subtrees, but increasing input can turn it into a chain. Red-black adds rules that bound height: black root, no red node with a red child, equal black height on every path and, in LLRB 2-3, no right-leaning red link once insertion completes. A red left link represents a logical two-key node, as in a 2-3 tree. `insertNode` inserts red —preserving black height— and repairs in order with three rules: rotate left a red right link, rotate right two consecutive left reds, and flip colours to split a temporary three-key logical node. Rotations preserve order because the in-order sequence does not change; `count` travels with its key. `redBlackTreeSort` and `rbInsert` blacken the root after **every** completed insertion.

**ES:** Con `d` claves distintas la altura es $O(\log(d+1))$; construir cuesta $O(n \log(d+1))$ y emitir $O(n)$ con `append` amortizado $O(1)$, **no** $O(\log n)$. Ejemplo: insertar `1` deja raíz negra `1`; insertar `2` produce raíz `2` negra con hijo izquierdo `1` rojo (rotación izquierda); insertar `3` termina con raíz `2` y dos hijos negros (cambio de colores y ennegrecido); reinsertar `2` incrementa su contador y no crea otro nodo. El recorrido in-order emite izquierda, la clave repetida `count` veces y derecha: por inducción, la salida queda ordenada y conserva todas las apariciones.

**EN:** With `d` distinct keys the height is $O(\log(d+1))$; building costs $O(n \log(d+1))$ and emission $O(n)$ with amortized $O(1)$ `append`, **not** $O(\log n)$. Example: inserting `1` leaves black root `1`; inserting `2` yields black root `2` with red left child `1` (left rotation); inserting `3` ends with root `2` and two black children (colour flip and blackening); reinserting `2` increments its count and creates no node. In-order traversal emits left, the key repeated `count` times, then right: by induction, output is sorted and preserves every occurrence.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Ausencia como `nil` en `ref seq[int]` | `Option[seq[int]]` o centinela `-1` | Nim distingue `nil` de una secuencia vacía presente (`@[]`), y la Fase 1 no introduce `Option` por preferencia. El centinela `-1` colisionaría con un entero válido. / Nim distinguishes `nil` from a present empty sequence (`@[]`), and Phase 1 does not introduce `Option` by preference. The `-1` sentinel would collide with a valid integer. |
| `RedBlackNode` como `ref object` | `object` por valor | El LLRB comparte nodos entre padres e hijos y muta enlaces y colores; `ref` da aliasing sin copiar subárboles. / LLRB shares nodes between parents and children and mutates links and colours; `ref` provides aliasing without copying subtrees. |
| `RbTree` como `object` que envuelve la raíz | Exponer directamente `RedBlackNode` como raíz mutable | Encapsula la raíz y permite que `rbInsert` la ennegrezca; la suite observa sin poder reemplazarla. / Encapsulates the root and lets `rbInsert` blacken it; the suite can observe but not replace it. |
| Superficie de prueba exportada (Vía B) | Tests dentro del módulo (Vía A) | En Nim un módulo de test separado no accede a símbolos privados; la especificación autoriza declarar `heapBuild`, `siftDown`, `rbEmpty`/`rbInsert`/`rbToSequence` e inspectores `rb*`. / In Nim a separate test module cannot access private symbols; the specification authorises declaring `heapBuild`, `siftDown`, `rbEmpty`/`rbInsert`/`rbToSequence`, and `rb*` inspectors. |
| `sift_down` iterativo y quick que itera la partición mayor | Recursión en ambas particiones y en ambos descensos | Acota la pila a $O(\log n)$ sin cambiar el resultado ni la complejidad temporal. / Bounds the stack to $O(\log n)$ without changing the result or time complexity. |
| Suite en un archivo con seis suites lógicas | Un archivo por algoritmo | Las cuatro variantes comparten el mismo contrato de ordenamiento y los mismos casos; separarlas por archivo duplicaría la tabla sin aislar nada. / The four variants share the same sorting contract and cases; splitting by file would duplicate the table without isolating anything. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` como indicador conceptual | `nil` sobre `ref seq[int]` | Nim no permite `nil` en `seq[int]` (tipo valor); `ref seq[int]` ofrece la ausencia nativa y distingue `nil` de `@[]` sin envoltorios de Fase 4. / Nim does not allow `nil` in `seq[int]` (value type); `ref seq[int]` gives native absence and distinguishes `nil` from `@[]` without Phase 4 wrappers. |
| `NIL` como hoja conceptual del árbol | `nil` de `RedBlackNode` | `nil` es la referencia nula nativa; `isRed(nil)` devuelve `false` y no se leen campos. / `nil` is the native null reference; `isRed(nil)` returns `false` and no fields are read. |
| `RED` / `BLACK` | `enum RedBlackColor = red, black` | Nim aplica *style check* a los identificadores de tipo y enumeración en minúscula; el valor es el mismo. / Nim's style check lowercases type and enum identifiers; the value is unchanged. |
| `swap(arr, i, j)` | `swapAt(arr, i, j)` privado | `std/algorithm.swap` es una rutina de biblioteca; el intercambio del algoritmo es código propio. / `std/algorithm.swap` is a library routine; the algorithm's swap is own code. |
| `copy_sequence(arr)` | `copySeq` privado y `mergeSortCopy` sobre `seq[int]` | La copia es solo del contenedor y se reserva con `newSeq`; los enteros no se clonan. / The copy is container-only and allocated with `newSeq`; integers are not cloned. |
| `left = merge_sort(slice(arr, 0, mid))` | `mergeSortCopy(arr[0 ..< mid])` y `arr[mid .. ^1]` | El *slice* de Nim devuelve una copia propia, no una vista: el tiempo sigue siendo $O(n \log n)$, la memoria viva $O(n)$ y la asignación acumulada $O(n \log n)$ (declarada en _Limitaciones_). / Nim's slice returns an owned copy, not a view: time remains $O(n \log n)$, live memory $O(n)$ and cumulative allocation $O(n \log n)$ (declared under _Known limitations_). |
| `sift_down` público con límites `0 <= root < n <= size(arr)` | `siftDown` valida antes de mutar y devuelve `nil` si la llamada es inválida | La especificación exige que una llamada pública inválida devuelva `absent`; aquí `nil`, sin ocultarla como éxito ni mutar la secuencia. / The specification requires an invalid public call to return `absent`; here `nil`, without hiding it as success or mutating the sequence. |
| `rb_free(tree)` si hay memoria manual | No aplica / Not applicable | Nim gestiona la memoria (ORC); no hay liberación manual que exponer. / Nim manages memory (ORC); there is no manual release to expose. |
| Ubicación esperada `test/efficient_sort_test.ext` + `test/run_tests.ext` | `tests/efficient_sort_tests.nim` y `nimble test` | Convención idiomática de Nim y Nimble, ya usada por las bases del lenguaje. / Idiomatic Nim and Nimble convention, already used by the language bases. |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quickSort(arr)` | Entrada ausente / Absent input | `nil` | `quickSort(nil) == nil` |
| `mergeSort(arr)` | Entrada ausente / Absent input | `nil` | `mergeSort(nil) == nil` |
| `heapSort(arr)` | Entrada ausente / Absent input | `nil` | `heapSort(nil) == nil` |
| `redBlackTreeSort(arr)` | Entrada ausente / Absent input | `nil` | `redBlackTreeSort(nil) == nil` |
| `heapBuild(arr)` | Entrada ausente / Absent input | `nil` | `heapBuild(nil) == nil` |
| `siftDown(arr, n, root)` | Límites inválidos (`arr == nil`, `n <= 0`, `n > arr[].len`, `root < 0`, `root >= n`) / Invalid bounds | `nil`, sin mutación / `nil`, no mutation | `siftDown(newArr(@[12, 11, 13, 5, 6, 7]), 3, 3) == nil` |
| Las cuatro operaciones / All four operations | Entrada vacía / Empty input | **No es fallo**: secuencia vacía presente / **Not a failure**: present empty sequence | `quickSort(newArr(@[])) == @[]` |
| Las cuatro operaciones / All four operations | Ausencia frente a `[]`, `[0]` y `[-1]` | `nil` frente a secuencias presentes / `nil` versus present sequences | test «should keep absent input distinct from [], [0] and [-1]» |

**ES:** Ninguna operación lanza excepciones de validación ni devuelve códigos numéricos o booleanos de éxito. La ausencia se comprueba antes de leer tamaño o contenido.

**EN:** No operation throws validation exceptions or returns numeric or boolean success codes. Absence is checked before reading size or contents.

---

## ✅ Cobertura de pruebas / Test coverage

**ES:** Mapa `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`: las cuatro variantes de ordenamiento comparten los 10 casos de la tabla y el caso de ausencia; los helpers de heap tienen su grupo de invariantes y el árbol su grupo propio. Todo vive en `tests/efficient_sort_tests.nim` y lo ejecuta `nimble test` (o `nim c -r tests/efficient_sort_tests.nim`), que propaga el fallo al proceso.

**EN:** Map `unit/variant → applicable cases → logical group → file/suite → runner`: the four sorting variants share the table's 10 cases and the absence case; the heap helpers have their own invariant group and the tree its own group. Everything lives in `tests/efficient_sort_tests.nim` and runs under `nimble test` (or `nim c -r tests/efficient_sort_tests.nim`), which propagates failures to the process.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `tests/efficient_sort_tests.nim:54` | Suites `<variante> sorting and ownership`, 4 variantes. / `<variant> sorting and ownership` suites, 4 variants. |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `tests/efficient_sort_tests.nim:55` | Comprueba frecuencias con `sorted`; multiplicidad conservada. / Checks frequencies with `sorted`; multiplicity preserved. |
| Todos iguales / All equal | Sí / Yes | `tests/efficient_sort_tests.nim:56` | Cubre el avance en igualdad de Hoare. / Covers Hoare's advance on equality. |
| Ascendente / Ascending | Sí / Yes | `tests/efficient_sort_tests.nim:57` | Entrada ya ordenada. / Already sorted input. |
| Secuencia ordenada inversamente / Reverse-ordered | Sí / Yes | `tests/efficient_sort_tests.nim:58` | Entrada inversa de seis elementos. / Six-element reverse input. |
| Secuencia de tamaño impar y par / Odd and even sized | Sí / Yes | `tests/efficient_sort_tests.nim:59-60` | `[3, 1, 2]` y `[4, 2, 1, 3]`. |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `tests/efficient_sort_tests.nim:61` | `[0, -5, 7, -2, 3]`; el orden usual cubre negativos. / Ordinary ordering covers negatives. |
| Dos elementos / Two elements | Sí / Yes | `tests/efficient_sort_tests.nim:62-63` | `[2, 1]`, `[1, 2]` y `[1, 1]`. |
| Negativos repetidos / Repeated negatives | Sí / Yes | `tests/efficient_sort_tests.nim:64-65` | `[-1, 0, -1]`. |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `tests/efficient_sort_tests.nim:66-67` | `[1]` y `[]`; el vacío devuelve una secuencia vacía presente. / `[1]` and `[]`; empty returns a present empty sequence. |
| Entrada ausente, si es representable / Absent input, if representable | Sí / Yes | `tests/efficient_sort_tests.nim:115-122` | Un test por variante: `nil` distinto de `[]`, `[0]` y `[-1]`. / One test per variant: `nil` distinct from `[]`, `[0]`, `[-1]`. |
| Propiedad y mutabilidad / Ownership and mutation | Sí / Yes | `tests/efficient_sort_tests.nim:89-107` | Quick/heap: misma referencia y contenido ordenado; merge/rojo-negro: referencia distinta y entrada intacta, también en vacío y singleton. / Quick/heap: same reference and sorted contents; merge/red-black: different reference and untouched input, including empty and singleton. |
| Heap: padre >= hijos tras construir y tras cada extracción / parent >= children after build and each extraction | Sí / Yes | `tests/efficient_sort_tests.nim:139-163` | Cinco tamaños, incluido `[4, 2, 1, 3]` para el nodo con solo hijo izquierdo; también sufijo ordenado y prefijo `<=` sufijo. / Five sizes, including `[4, 2, 1, 3]` for the left-child-only node; also sorted suffix and prefix `<=` suffix. |
| Heap: llamada inválida a `siftDown` / invalid `siftDown` call | Sí / Yes | `tests/efficient_sort_tests.nim:165-168` | `nil` para `n > len`, `root >= n` y `root < 0`. / `nil` for `n > len`, `root >= n`, and `root < 0`. |
| Árbol: invariantes tras cada inserción / Tree: invariants after each insertion | Sí / Yes | `tests/efficient_sort_tests.nim:203-210` | Casos `[1, 2]`, `[3, 2, 1]`, `[3, 1, 2]`, `[1..7]`, su inversa y `[2, 2, 1, 3, 2]` (`tests/efficient_sort_tests.nim:75-81`); orden ABB con límites de ancestros, raíz negra, sin rojo-rojo, igual altura negra, sin enlace rojo derecho y suma de contadores. / Cases `[1, 2]`, `[3, 2, 1]`, `[3, 1, 2]`, `[1..7]`, its reverse, and `[2, 2, 1, 3, 2]`; BST order with ancestor bounds, black root, no red-red, equal black height, no right red link, and count sum. |

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| `mergeSort` copia cada mitad en un `seq` nuevo al dividir / `mergeSort` copies each half into a new `seq` while dividing | Memoria viva $O(n)$, pero asignación acumulada $O(n \log n)$; el tiempo sigue en $O(n \log n)$. / Live memory $O(n)$ but cumulative allocation $O(n \log n)$; time stays $O(n \log n)$. | Sustituir los *slices* por `toOpenArray` y una firma con desplazamiento si se busca eliminar las copias por nivel. / Replace the slices with `toOpenArray` and an offset-aware signature to remove per-level copies. |
| Nim no garantiza *tail call optimization* / Nim does not guarantee tail-call optimization | Ninguno práctico: `mergeSortCopy` y `appendInOrder` llegan a $O(\log n)$ de pila y `quickSortHelper` a $O(\log n)$ por recurrir la partición menor. / No practical impact: `mergeSortCopy` and `appendInOrder` reach $O(\log n)$ stack and `quickSortHelper` $O(\log n)$ by recursing the smaller partition. | La iteración ya se usa donde acota la pila (quick y `sift_down`). / Iteration is already used where it bounds the stack (quick and `sift_down`). |

---

## 📝 Notas de implementación / Implementation Notes

**ES:** **Ausencia y propiedad.** `ref seq[int]` es el tipo de entrada y salida de las cuatro operaciones. `nil` es la ausencia y se comprueba antes de leer `len`; `@[]` es una salida presente. Quick y heap mutan la secuencia recibida y devuelven la misma referencia (también con cero o un elemento); merge y rojo-negro reservan `new(result)` y una secuencia nueva, y no tocan la entrada. La suite verifica ambas cosas comparando referencias e inspeccionando la entrada original.

**EN:** **Absence and ownership.** `ref seq[int]` is the input and output type of all four operations. `nil` is absence and is checked before reading `len`; `@[]` is a present output. Quick and heap mutate the received sequence and return the same reference (also with zero or one element); merge and red-black allocate `new(result)` and a new sequence, and leave the input untouched. The suite verifies both by comparing references and inspecting the original input.

**ES:** **Memoria.** El compilador usa el gestor `orc`; los nodos del LLRB son `ref object` y los subárboles no se copian al reparar, solo se reenlazan en las rotaciones. `RbTree` es un `object` por valor que envuelve la raíz, así que `rbInsert(tree, value)` la reemplaza por la raíz reparada y ennegrecida. No hay `rb_free` porque Nim no expone liberación manual.

**EN:** **Memory.** The compiler uses the `orc` manager; LLRB nodes are `ref object` and subtrees are not copied during repair, only relinked by rotations. `RbTree` is a value `object` wrapping the root, so `rbInsert(tree, value)` replaces it with the repaired, blackened root. There is no `rb_free` because Nim exposes no manual release.

**ES:** **Recursión e iteración.** `quickSortHelper` itera la partición mayor y recurre la menor (pila $O(\log n)$); `siftDownImpl` es iterativo y no usa pila; `mergeSortCopy` divide a la mitad (profundidad $O(\log n)$); `insertNode` y `appendInOrder` recorren la altura del árbol ($O(\log(d+1))$). La emisión usa `result.add`, amortizado $O(1)$, de modo que el recorrido es $\Theta(n)$.

**EN:** **Recursion and iteration.** `quickSortHelper` iterates the larger partition and recurses the smaller one ($O(\log n)$ stack); `siftDownImpl` is iterative and uses no stack; `mergeSortCopy` halves ($O(\log n)$ depth); `insertNode` and `appendInOrder` walk the tree height ($O(\log(d+1))$). Emission uses `result.add`, amortized $O(1)$, so traversal is $\Theta(n)$.

**ES:** **Superficie de prueba (Vía B).** Los nodos y las reparaciones son privados; el contrato exporta `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence` y los inspectores `rbRoot`, `rbKey`, `rbCount`, `rbIsRed`, `rbLeft`, `rbRight`. `siftDown` valida `0 <= root < n <= arr[].len` antes de mutar y devuelve `nil` si no se cumple. La lógica que comprueba las invariantes vive en `tests/` (`checkHeapPrefix`, `checkSortedSuffix`, `checkNode`, `checkTree`), nunca en un booleano opaco dentro de `src/`: un in-order de enteros solo probaría orden, no balance.

**EN:** **Test surface (Path B).** Nodes and repairs are private; the contract exports `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence`, and the inspectors `rbRoot`, `rbKey`, `rbCount`, `rbIsRed`, `rbLeft`, `rbRight`. `siftDown` validates `0 <= root < n <= arr[].len` before mutating and returns `nil` otherwise. The logic checking the invariants lives in `tests/` (`checkHeapPrefix`, `checkSortedSuffix`, `checkNode`, `checkTree`), never in an opaque boolean inside `src/`: an integer in-order would only prove ordering, not balance.

**ES:** **Pruebas.** Un único archivo con seis suites `unittest`: cuatro de ordenamiento y propiedad (una por variante), una de invariantes de heap y una de invariantes rojo-negro. Cada test recibe su propio `newArr`, así que la mutación de una variante no contamina a otra ni a otro caso. `std/algorithm.sort` solo se usa en la suite para contra-verificar frecuencias; nunca dentro de los algoritmos. El runner es `nimble test`, que ejecuta `nim c -r tests/efficient_sort_tests.nim` y devuelve su código de salida.

**EN:** **Tests.** A single file with six `unittest` suites: four for sorting and ownership (one per variant), one for heap invariants, and one for red-black invariants. Each test gets its own `newArr`, so one variant's mutation cannot contaminate another variant or case. `std/algorithm.sort` is used only in the suite to cross-check frequencies; never inside the algorithms. The runner is `nimble test`, which executes `nim c -r tests/efficient_sort_tests.nim` and returns its exit code.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_. / **EN:** Every specification case has its row in _Test coverage_.
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y su coste real/mutabilidad están en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and its actual cost/mutability are in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort.html) |
| Guía de implementación / Implementation guide | [`implementations/08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/implementations/08_Efficient_Sort.html) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/`](../data_structures_basics/) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/`](../../foundations/numbers/) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](https://yorche3.github.io/programming_languages/core/00_Project_Initialization_Guide.html) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](https://yorche3.github.io/programming_languages/AGENT_Template.html) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](https://yorche3.github.io/programming_languages/WORKFLOW.html) |
| Documentación oficial del lenguaje / Language official docs | [Nim Programming Language](https://nim-lang.org/docs/) |
