type
  RedBlackColor = enum
    red, black

  RedBlackNode* = ref object
    key, count: int
    color: RedBlackColor
    left, right: RedBlackNode

  RbTree* = object
    root: RedBlackNode

proc quickSort*(arr: ref seq[int]): ref seq[int] =
  nil

proc mergeSort*(arr: ref seq[int]): ref seq[int] =
  nil

proc heapSort*(arr: ref seq[int]): ref seq[int] =
  nil

proc redBlackTreeSort*(arr: ref seq[int]): ref seq[int] =
  nil

# Test surface for observing heap and red-black invariants.
proc heapBuild*(arr: ref seq[int]): ref seq[int] =
  nil

proc siftDown*(arr: ref seq[int], n, root: int): ref seq[int] =
  ## Requires 0 <= root < n <= arr[].len; invalid calls return nil.
  nil

proc rbEmpty*(): RbTree =
  default(RbTree)

proc rbInsert*(tree: var RbTree, value: int) =
  discard

proc rbToSequence*(tree: RbTree): seq[int] =
  default(seq[int])

proc rbRoot*(tree: RbTree): RedBlackNode =
  nil

proc rbKey*(node: RedBlackNode): int =
  ## Requires a non-nil node.
  default(int)

proc rbCount*(node: RedBlackNode): int =
  ## Requires a non-nil node.
  default(int)

proc rbIsRed*(node: RedBlackNode): bool =
  false

proc rbLeft*(node: RedBlackNode): RedBlackNode =
  ## Requires a non-nil node.
  nil

proc rbRight*(node: RedBlackNode): RedBlackNode =
  ## Requires a non-nil node.
  nil
