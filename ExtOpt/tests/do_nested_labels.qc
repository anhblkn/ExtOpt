// Own test: nested do-while inside do-while and while; distinct labels.
let outer = 0;
let total = 0;
do {
    let inner = 0;
    do {
        total = total + 1;
        inner = inner + 1;
    } while (inner < 3);
    while (inner > 0) { inner = inner - 1; }
    outer = outer + 1;
} while (outer < 4);
print(total);
