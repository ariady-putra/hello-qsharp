import Std.Convert.ResultArrayAsInt;

@EntryPoint()
operation GenerateRandomNumber() : Int {
    let min = 25;
    let max = 50;
    let bound = max - min;

    let nBits = CalcBits(bound, 0);
    // use qz = Qubit[nBits];

    mutable result = -1;
    while (result < 0 or result > bound) {
        mutable bits = [];
        for idxBit in 1..nBits {
            bits += [GenerateRandomBit()];
        }

        // ApplyQFT(qz); // convenient, but less efficient than GenerateRandomBit loop
        // let bits = MeasureEachZ(qz);

        result = ResultArrayAsInt(bits);
    }

    // ResetAll(qz);

    return min + result;
}

operation GenerateRandomBit() : Result {
    use q = Qubit(); // Allocate a qubit

    H(q); // Put the qubit into a superposition state - Set the qubit into superposition of 0 and 1 using the Hadamard transformation function

    let bit = M(q); // Measure the qubit

    Reset(q); // Reset the qubit - In Q#, a qubit must be in the |0> state before you can release the qubit

    return bit;
}

operation CalcBits(n : Int, b : Int) : Int {
    // if (2^b > n) { return b; }
    if (1 <<< b > n) { return b; } // 1 <<< b == 2^b
    return CalcBits(n, b + 1);
}
