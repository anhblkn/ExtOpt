// Literal factorial formula: C(n,k) = n! / (k! * (n-k)!).
// Adapted copy of choose_factorials.qc: only the k! loop uses do-while.
// Use 0 <= k <= n <= 12 with QuectoC's signed 32-bit integers.
// 12! = 479001600 fits; 13! does not.

let n = 10;
let k = 6;
let remaining = n - k;
let factorialN = 1;
let factorialK = 1;
let factorialRemaining = 1;
let i = 0;

// First factorial: n!.
for (i = 2; i <= n; i = i + 1) {
    factorialN = factorialN * i;
}

// Second factorial: k!, using do-while this time (Part IV).
// factorialK = 1 from its declaration; i = 2. The guard keeps 0! = 1! = 1,
// because a do-while body always runs at least once.
i = 2;
if (k >= 2) {
    do {
        factorialK = factorialK * i;
        i = i + 1;
    } while (i <= k);
}

// Third factorial: (n-k)!.
for (i = 2; i <= remaining; i = i + 1) {
    factorialRemaining = factorialRemaining * i;
}

let denominator = factorialK * factorialRemaining;
let combinations = factorialN / denominator;

print("CHOOSE USING THREE FACTORIALS");
print("n:");
print(n);
print("k:");
print(k);
print("n!:");
print(factorialN);
print("k!:");
print(factorialK);
print("(n-k)!:");
print(factorialRemaining);
print("Denominator k! * (n-k)!:");
print(denominator);
print("Choose(n,k):");
print(combinations);
