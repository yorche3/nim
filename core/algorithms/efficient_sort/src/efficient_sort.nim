## Ordenamientos por comparación del módulo 08 (spec `08_Efficient_Sort.md`).
##
## Contrato: una entrada ausente (`nil`) devuelve ausencia; una entrada vacía devuelve una
## secuencia vacía presente. Sin excepciones para validar las entradas.
##
## Propiedad de la salida:
## * `quickSort` y `heapSort` ordenan in-place y devuelven la misma referencia recibida,
##   incluso para cero o un elemento.
## * `mergeSort` y `redBlackTreeSort` devuelven una referencia nueva, con una secuencia propia,
##   sin modificar la entrada, incluso para cero o un elemento.
##
## Costes: quick es Hoare con pivote central, `O(n log n)` en promedio y `O(n^2)` en el peor
## caso, con pila `O(log n)` porque solo recurre la partición menor; merge es `O(n log n)` en
## todos los casos, estable y con buffer auxiliar `O(n)`; heap es `O(n log n)` con `O(1)`
## auxiliar sobre la secuencia mutable y construcción bottom-up `O(n)`; el árbol rojo-negro
## LLRB 2-3 construye en `O(n log(d + 1))` y emite en `Θ(n)` repitiendo el contador de cada
## clave.
##
## Adaptación declarada: `seq[int]` es la secuencia plana elegida (acceso y escritura
## indexados constantes). `algorithm.sort` no se usa en ningún algoritmo: los nodos del árbol
## son privados y la suite los observa con los inspectores `rb*` (Vía B).

type
  RedBlackColor = enum
    red, black

  RedBlackNode* = ref object
    key, count: int
    color: RedBlackColor
    left, right: RedBlackNode

  RbTree* = object
    root: RedBlackNode

# ===== Helpers internos =====

proc swapAt(arr: var seq[int], i, j: int) =
  let temp = arr[i]
  arr[i] = arr[j]
  arr[j] = temp

proc copySeq(arr: seq[int]): seq[int] =
  ## Copia independiente: los valores son enteros, no objetos que deban clonarse.
  result = newSeq[int](arr.len)
  for i in 0 ..< arr.len:
    result[i] = arr[i]

# ===== Quick Sort: Hoare con pivote central =====

proc partition(arr: var seq[int], low, high: int): int =
  ## Partición de Hoare. Devuelve una frontera `j` con `low <= j < high`, no la posición
  ## final del pivote.
  let pivot = arr[low + ((high - low) shr 1)]
  var i = low
  var j = high
  while true:
    while i < high and arr[i] < pivot:
      inc i
    while j > low and arr[j] > pivot:
      dec j
    if i >= j:
      return j
    swapAt(arr, i, j)
    inc i
    dec j

proc quickSortHelper(arr: var seq[int], low, high: int) =
  ## Recurre solo la partición menor e itera la mayor: pila `O(log n)`.
  var lo = low
  var hi = high
  while lo < hi:
    let p = partition(arr, lo, hi)
    if p - lo < hi - p - 1:
      quickSortHelper(arr, lo, p)
      lo = p + 1
    else:
      quickSortHelper(arr, p + 1, hi)
      hi = p

proc quickSort*(arr: ref seq[int]): ref seq[int] =
  ## Ordena in-place y devuelve la misma secuencia.
  if arr == nil:
    return nil
  if arr[].len <= 1:
    return arr
  quickSortHelper(arr[], 0, arr[].len - 1)
  return arr

# ===== Merge Sort: división a la mitad y fusión estable =====

proc merge(left, right: seq[int]): seq[int] =
  ## Fusiona dos secuencias ordenadas; la izquierda gana en igualdad.
  result = newSeqOfCap[int](left.len + right.len)
  var i = 0
  var j = 0
  while i < left.len and j < right.len:
    if left[i] <= right[j]:
      result.add left[i]
      inc i
    else:
      result.add right[j]
      inc j
  while i < left.len:
    result.add left[i]
    inc i
  while j < right.len:
    result.add right[j]
    inc j

proc mergeSortCopy(arr: seq[int]): seq[int] =
  ## Reconstruye por niveles; la copia base cubre los tamaños cero y uno.
  if arr.len <= 1:
    return copySeq(arr)
  let mid = arr.len shr 1
  return merge(mergeSortCopy(arr[0 ..< mid]), mergeSortCopy(arr[mid .. ^1]))

proc mergeSort*(arr: ref seq[int]): ref seq[int] =
  ## Devuelve una secuencia nueva y preserva la entrada, incluso para cero o un elemento.
  if arr == nil:
    return nil
  new(result)
  result[] = mergeSortCopy(arr[])

# ===== Heap Sort: max-heap plano con sift_down iterativo =====

proc siftDownImpl(arr: var seq[int], n, root: int) =
  ## Sift-down iterativo; requiere `0 <= root < n <= arr.len`.
  var current = root
  let half = n shr 1
  while current < half:
    var largest = current
    let left = 2 * current + 1
    if arr[left] > arr[largest]:
      largest = left
    if left + 1 < n and arr[left + 1] > arr[largest]:
      largest = left + 1
    if largest == current:
      return
    swapAt(arr, current, largest)
    current = largest

proc heapSort*(arr: ref seq[int]): ref seq[int] =
  ## Max-heap plano. Ordena in-place y devuelve la misma secuencia.
  if arr == nil:
    return nil
  let n = arr[].len
  if n <= 1:
    return arr
  for i in countdown((n shr 1) - 1, 0):
    siftDownImpl(arr[], n, i)
  for last in countdown(n - 1, 1):
    swapAt(arr[], 0, last)
    siftDownImpl(arr[], last, 0)
  return arr

# ===== Red-Black Tree Sort: LLRB 2-3 con contador =====

proc isRed(node: RedBlackNode): bool =
  ## `nil` es la hoja conceptual negra: el resultado es falso y no se leen campos.
  node != nil and node.color == red

proc opposite(color: RedBlackColor): RedBlackColor =
  if color == red:
    black
  else:
    red

proc rotateLeft(node: RedBlackNode): RedBlackNode =
  ## Rotación izquierda; transfiere el color del enlace y devuelve la nueva raíz.
  let child = node.right
  node.right = child.left
  child.left = node
  child.color = node.color
  node.color = red
  child

proc rotateRight(node: RedBlackNode): RedBlackNode =
  ## Rotación derecha; transfiere el color del enlace y devuelve la nueva raíz.
  let child = node.left
  node.left = child.right
  child.right = node
  child.color = node.color
  node.color = red
  child

proc flipColors(node: RedBlackNode) =
  ## Cambia el color del nodo y de sus dos hijos rojos.
  node.color = opposite(node.color)
  node.left.color = opposite(node.left.color)
  node.right.color = opposite(node.right.color)

proc newNode(value: int): RedBlackNode =
  RedBlackNode(key: value, count: 1, color: red, left: nil, right: nil)

proc insertNode(node: RedBlackNode, value: int): RedBlackNode =
  ## Inserta reparando con las tres reglas en orden; puede devolver una raíz roja.
  if node == nil:
    return newNode(value)
  if value < node.key:
    node.left = insertNode(node.left, value)
  elif value > node.key:
    node.right = insertNode(node.right, value)
  else:
    inc node.count
  var root = node
  if isRed(root.right) and not isRed(root.left):
    root = rotateLeft(root)
  if isRed(root.left) and isRed(root.left.left):
    root = rotateRight(root)
  if isRed(root.left) and isRed(root.right):
    flipColors(root)
  root

proc appendInOrder(node: RedBlackNode, result: var seq[int]) =
  ## Recorre in-order y añade cada clave `count` veces: emisión `Θ(n)`.
  if node == nil:
    return
  appendInOrder(node.left, result)
  for _ in 0 ..< node.count:
    result.add node.key
  appendInOrder(node.right, result)

proc redBlackTreeSort*(arr: ref seq[int]): ref seq[int] =
  ## Inserta en un LLRB con contador, recorre in-order y devuelve una secuencia nueva.
  if arr == nil:
    return nil
  var root: RedBlackNode = nil
  for value in arr[]:
    root = insertNode(root, value)
    root.color = black
  new(result)
  appendInOrder(root, result[])

# Test surface for observing heap and red-black invariants.

proc heapBuild*(arr: ref seq[int]): ref seq[int] =
  ## Construcción bottom-up `O(n)` sobre la secuencia recibida; devuelve la misma referencia.
  if arr == nil:
    return nil
  let n = arr[].len
  for i in countdown((n shr 1) - 1, 0):
    siftDownImpl(arr[], n, i)
  return arr

proc siftDown*(arr: ref seq[int], n, root: int): ref seq[int] =
  ## Requires 0 <= root < n <= arr[].len; invalid calls return nil.
  if arr == nil or n <= 0 or n > arr[].len or root < 0 or root >= n:
    return nil
  siftDownImpl(arr[], n, root)
  return arr

proc rbEmpty*(): RbTree =
  ## Árbol vacío: la raíz ausente es la hoja conceptual negra.
  RbTree(root: nil)

proc rbInsert*(tree: var RbTree, value: int) =
  ## Inserción completa: repara el camino recorrido y pinta la raíz de negro.
  let root = insertNode(tree.root, value)
  root.color = black
  tree.root = root

proc rbToSequence*(tree: RbTree): seq[int] =
  ## Emisión in-order: presente y posiblemente vacía, nunca ausente.
  appendInOrder(tree.root, result)

proc rbRoot*(tree: RbTree): RedBlackNode =
  tree.root

proc rbKey*(node: RedBlackNode): int =
  ## Requires a non-nil node.
  node.key

proc rbCount*(node: RedBlackNode): int =
  ## Requires a non-nil node.
  node.count

proc rbIsRed*(node: RedBlackNode): bool =
  node != nil and node.color == red

proc rbLeft*(node: RedBlackNode): RedBlackNode =
  ## Requires a non-nil node.
  node.left

proc rbRight*(node: RedBlackNode): RedBlackNode =
  ## Requires a non-nil node.
  node.right
