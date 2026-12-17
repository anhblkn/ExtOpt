// Isolated k! loop from choose_factorials_do_while.qc. k=6 gives 720.
// Valid bounds: 0 <= k <= 12.
let k = 0;
let factorialK = 1;
let i = 2;
if (k >= 2) {
    do {
        factorialK = factorialK * i;
        i = i + 1;
    } while (i <= k);
}
print(factorialK);
