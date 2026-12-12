import std/[algorithm, tables]
import unittest

import efficient_sort

# Casos de prueba de la especificación 08_Efficient_Sort.md (11 filas).
#
# Indicadores: la entrada ausente es `nil` (`ref seq[int]`), distinta de una
# secuencia vacía presente; ningún fallo lanza excepciones.
#
# Adaptación declarada: los nodos del árbol son privados, así que el grupo de
# invariantes usa los inspectores `rb*` del contrato (Vía B) y la lógica de
# validación vive aquí.
type
    Sorter = proc(arr: ref seq[int]): ref seq[int] {.nimcall.}

    SortCase = object
        name: string
        inputs: seq[seq[int]]
        expecteds: seq[seq[int]]

    SortVariant = object
        name: string
        sorter: Sorter
        inPlace: bool

const
    unorderedInput = @[12, 11, 13, 5, 6, 7]
    unorderedOutput = @[5, 6, 7, 11, 12, 13]
    duplicatesInput = @[4, 10, 3, 5, 1, 4]
    duplicatesOutput = @[1, 3, 4, 4, 5, 10]
    allEqualInput = @[5, 5, 5]
    ascendingInput = @[1, 2, 3, 4, 5]
    reverseInput = @[9, 8, 7, 6, 5, 4]
    reverseOutput = @[4, 5, 6, 7, 8, 9]
    oddSizedInput = @[3, 1, 2]
    oddSizedOutput = @[1, 2, 3]
    evenSizedInput = @[4, 2, 1, 3]
    evenSizedOutput = @[1, 2, 3, 4]
    negativesInput = @[0, -5, 7, -2, 3]
    negativesOutput = @[-5, -2, 0, 3, 7]
    twoDescendingInput = @[2, 1]
    twoAscendingInput = @[1, 2]
    twoEqualInput = @[1, 1]
    repeatedNegativesInput = @[-1, 0, -1]
    repeatedNegativesOutput = @[-1, -1, 0]
    singleInput = @[1]
    emptyInput: seq[int] = @[]
    zeroInput = @[0]
    minusOneInput = @[-1]

let
    sortCases = [
        SortCase(name: "unordered sequence", inputs: @[unorderedInput], expecteds: @[unorderedOutput]),
        SortCase(name: "sequence with duplicates", inputs: @[duplicatesInput], expecteds: @[duplicatesOutput]),
        SortCase(name: "all equal", inputs: @[allEqualInput], expecteds: @[allEqualInput]),
        SortCase(name: "ascending", inputs: @[ascendingInput], expecteds: @[ascendingInput]),
        SortCase(name: "reverse-ordered sequence", inputs: @[reverseInput], expecteds: @[reverseOutput]),
        SortCase(name: "odd and even sized sequences", inputs: @[oddSizedInput, evenSizedInput],
                 expecteds: @[oddSizedOutput, evenSizedOutput]),
        SortCase(name: "sequence with negatives", inputs: @[negativesInput], expecteds: @[negativesOutput]),
        SortCase(name: "two elements", inputs: @[twoDescendingInput, twoAscendingInput, twoEqualInput],
                 expecteds: @[twoAscendingInput, twoAscendingInput, twoEqualInput]),
        SortCase(name: "repeated negatives", inputs: @[repeatedNegativesInput],
                 expecteds: @[repeatedNegativesOutput]),
        SortCase(name: "single element and empty", inputs: @[singleInput, emptyInput],
                 expecteds: @[singleInput, emptyInput])]

    sortVariants = [
        SortVariant(name: "quickSort", sorter: quickSort, inPlace: true),
        SortVariant(name: "mergeSort", sorter: mergeSort, inPlace: false),
        SortVariant(name: "heapSort", sorter: heapSort, inPlace: true),
        SortVariant(name: "redBlackTreeSort", sorter: redBlackTreeSort, inPlace: false)]

    treeReferenceCases = {
        "[1, 2] (left rotation)": @[1, 2],
        "[3, 2, 1] (right rotation and colors)": @[3, 2, 1],
        "[3, 1, 2] (combined rotations)": @[3, 1, 2],
        "[1..7] (propagation)": @[1, 2, 3, 4, 5, 6, 7],
        "[7..1] (reverse propagation)": @[7, 6, 5, 4, 3, 2, 1],
        "[2, 2, 1, 3, 2] (counts)": @[2, 2, 1, 3, 2]}.toTable

proc newArr(values: seq[int]): ref seq[int] =
    new(result)
    result[] = values

# Helper compartido: ejecuta un caso de la tabla sobre una variante. Es una
# plantilla para que `check` quede dentro del bloque `test`.
template checkSortCase(variant: SortVariant, c: SortCase) =
    for i in 0 ..< c.inputs.len:
        let
            input = newArr(c.inputs[i])
            original = input[]
            label = variant.name & " / " & c.name & " #" & $(i + 1)
            output = variant.sorter(input)
        checkpoint(label)
        check output != nil
        if output != nil:
            check output[] == c.expecteds[i]
            check output[].len == c.inputs[i].len
            check sorted(output[]) == sorted(original)
            if variant.inPlace:
                check output == input
                check input[] == c.expecteds[i]
            else:
                check output != input
                check input[] == original

for variant in sortVariants:
    suite variant.name & " sorting and ownership":
        for c in sortCases:
            test variant.name & " should sort " & c.name:
                checkSortCase(variant, c)

        test variant.name & " should keep absent input distinct from [], [0] and [-1]":
            check variant.sorter(nil) == nil
            for values in [emptyInput, zeroInput, minusOneInput]:
                let output = variant.sorter(newArr(values))
                checkpoint(variant.name & " present input " & $values)
                check output != nil
                if output != nil:
                    check output[] == values

proc checkHeapPrefix(arr: seq[int], n: int, label: string) =
    for i in 0 ..< n:
        for child in [2 * i + 1, 2 * i + 2]:
            if child < n:
                checkpoint(label & ": parent index " & $i & " child " & $child)
                check arr[i] >= arr[child]

proc checkSortedSuffix(arr: seq[int], n: int, label: string) =
    checkpoint(label & ": suffix sorted and >= prefix")
    for i in n ..< arr.len:
        if i + 1 < arr.len:
            check arr[i] <= arr[i + 1]
        for j in 0 ..< n:
            check arr[j] <= arr[i]

suite "heap invariants":
    let heapInputs = {
        "odd size": unorderedInput,
        "even size": duplicatesInput,
        "reverse": reverseInput,
        "negatives": negativesInput,
        "size 4 (left child only)": evenSizedInput}.toTable

    for name, values in heapInputs:
        test "heap should keep parent >= children after build and each extraction: " & name:
            var arr = heapBuild(newArr(values))
            check arr != nil
            if arr != nil:
                check sorted(arr[]) == sorted(values)
                checkHeapPrefix(arr[], arr[].len, name & " after build")
                for last in countdown(arr[].len - 1, 1):
                    swap(arr[][0], arr[][last])
                    let stepped = siftDown(arr, last, 0)
                    check stepped != nil
                    if stepped != nil:
                        arr = stepped
                        let label = name & " after extraction to " & $last
                        checkHeapPrefix(arr[], last, label)
                        checkSortedSuffix(arr[], last, label)
                check arr[] == sorted(values)

    test "siftDown should return nil for invalid calls":
        check siftDown(newArr(unorderedInput), 7, 0) == nil
        check siftDown(newArr(unorderedInput), 3, 3) == nil
        check siftDown(newArr(unorderedInput), 3, -1) == nil

proc checkNode(node: RedBlackNode, lo, hi: int, hasLo, hasHi: bool,
               total: var int, label: string): int =
    ## Devuelve la altura negra del subárbol; suma los contadores en `total`.
    if node.isNil:
        return 1
    let key = rbKey(node)
    checkpoint(label & ": node " & $key)
    check (not hasLo) or key > lo
    check (not hasHi) or key < hi
    check rbCount(node) > 0
    total += rbCount(node)
    let
        left = rbLeft(node)
        right = rbRight(node)
    if rbIsRed(node):
        check left.isNil or not rbIsRed(left)
        check right.isNil or not rbIsRed(right)
    check right.isNil or not rbIsRed(right)
    let
        leftHeight = checkNode(left, lo, key, hasLo, true, total, label)
        rightHeight = checkNode(right, key, hi, true, hasHi, total, label)
    check leftHeight == rightHeight
    result = leftHeight + (if rbIsRed(node): 0 else: 1)

proc checkTree(tree: RbTree, inserted: int, label: string) =
    let root = rbRoot(tree)
    check root != nil
    if root != nil:
        var total = 0
        check not rbIsRed(root)
        discard checkNode(root, 0, 0, false, false, total, label)
        check total == inserted

suite "red-black tree invariants":
    for name, values in treeReferenceCases:
        test "tree should keep invariants after every insertion: " & name:
            var tree = rbEmpty()
            for i, value in values:
                rbInsert(tree, value)
                checkTree(tree, i + 1, name & " after inserting " & $value)
            check rbToSequence(tree) == sorted(values)
