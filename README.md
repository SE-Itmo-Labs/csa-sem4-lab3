# csa-sem4-lab3

инструкция [здесь](INSTRUCTIONS.md)

wrench variants [тут](https://github.com/ryukzak/wrench/blob/master/variants.md#big_to_little_endian)

wrench website [тут](https://wrench.edu.swampbuds.me/submit-form)

3 лаба введение [тут](https://youtu.be/LoPLetZS_2I)

### Часть 1 | acc32

[acc32](acc32.md)

[АЛУ ТУТ](https://gitlab.se.ifmo.ru/computer-systems/csa-rolling/-/blob/master/slides/07-08-09-processors-von-neumann-cisc-stack-risc.md)


```
upper_case_pstr
```

```python
def upper_case_pstr(s):
    """Convert a Pascal string to upper case.

    - Result string should be represented as a correct Pascal string.
    - Buffer size for the message -- `0x20`, starts from `0x00`.
    - End of input -- new line.
    - Initial buffer values -- `_`.

    Python example args:
        s (str): The input string.

    Returns:
        tuple: A tuple containing the upper case string and an empty string.
    """
    line, rest = read_line(s, 0x20)
    if line is None:
        return [overflow_error_value], rest
    return line.upper(), rest


assert upper_case_pstr('Hello\n') == ('HELLO', '')
# and mem[0..31]: 05 48 45 4c 4c 4f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f
assert upper_case_pstr('world\n') == ('WORLD', '')
# and mem[0..31]: 05 57 4f 52 4c 44 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f 5f
```

```
sum_n
```

```python
def sum_n(n):
    """Calculate the sum of numbers from 1 to n"""
    if n <= 0:
        return -1
    total = 0
    for i in range(1, n + 1):
        total += i
    return total


assert sum_n(5) == 15
assert sum_n(10) == 55

```