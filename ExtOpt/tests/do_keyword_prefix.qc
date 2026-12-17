// Own test: identifiers that start with "do" are not the keyword.
let done = 1;
let do2 = 2;
let double = done + do2;
do { double = double + 1; } while (double < 5);
print(double);
