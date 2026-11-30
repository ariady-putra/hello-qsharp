import Std.Diagnostics.DumpMachine;

@EntryPoint()
operation EntangleQubits() : (Int, Int, Int, Int) {
    mutable (numOnesQ1, numOnesQ2) = (0, 0);
    let count = 1_000;

    // allocate the qubits
    use qz = Qubit[2];
    let (q1, q2) = (qz[0], qz[1]);
    for test in 1..count {
        SetQubitState(q1, One);
        SetQubitState(q2, Zero);

        // q1 was "forced" to be "One"
        // q2 was "forced" to be "Zero"

        H(q1); // but now, q1 is put into superposition (50% chance of One, 50% chance of Zero)
        CNOT(q1, q2); // entangle q2 with q1. now q2's value should always be equal to q1
        // because q2=|0> and CNOT(0,0)=|00> and CNOT(1,0)=|11>

        // measure each qubit
        let results = MeasureEachZ(qz);
        let (resultQ1, resultQ2) = (results[0], results[1]);

        // count the number of "Ones" returned
        if resultQ1 == One { numOnesQ1 += 1; }
        if resultQ2 == One { numOnesQ2 += 1; }
    }

    ResetAll(qz); // reset the qubits

    // display the times that |0> is returned, and times that |1> is returned
    let (numZeroesQ1, numZeroesQ2) = (count - numOnesQ1, count - numOnesQ2);
    Message($"Q1 - Zeros: {numZeroesQ1}");
    Message($"Q1 - Ones: {numOnesQ1}");
    Message($"Q2 - Zeros: {numZeroesQ2}");
    Message($"Q2 - Ones: {numOnesQ2}");

    return (numZeroesQ1, numOnesQ1, numZeroesQ2, numOnesQ2);
}

operation CreateBellState() : (Result, Result) {
    // Entanglement with Hadamard and CNOT operations
    use qz = Qubit[2];
    let q1 = qz[0]; // is the control qubit
    let q2 = qz[1]; // will become the entangled qubit

    H(q1); // Put only the control qubit into an equal superposition state. To do so, apply an H operation to only the control qubit
    CNOT(q1, q2); // Apply a CNOT operation to the qubit pair

    DumpMachine();
    //  Basis | Amplitude      | Probability | Phase
    //  -----------------------------------------------
    //   |00⟩ |  0.7071+0.0000𝑖 |    50.0000% |   0.0000
    //   |11⟩ |  0.7071+0.0000𝑖 |    50.0000% |   0.0000
    //
    // it's only |00> and |11> because Qubit[2]=[0,0] and CNOT(0,0)=|00> and CNOT(1,0)=|11>
    // so there's no possibility for |01> and |10>

    let mz = MeasureEachZ(qz);
    let m1 = mz[0];
    let m2 = mz[1];

    ResetAll(qz);

    return (m1, m2);
}

operation CreateBellStateWithPauliZ() : (Result, Result) {
    use qz = Qubit[2];
    let q1 = qz[0];
    let q2 = qz[1];

    H(q1);
    Z(q1); // Apply the Pauli Z operation to the control qubit
    CNOT(q1, q2);

    DumpMachine();
    //  Basis | Amplitude      | Probability | Phase
    //  -----------------------------------------------
    //   |00⟩ |  0.7071+0.0000𝑖 |    50.0000% |   0.0000
    //   |11⟩ | −0.7071+0.0000𝑖 |    50.0000% |  -3.1416
    //
    // recall the Pauli Z gate: Z(0)=|0> and Z(1)=-|1>
    // that's why only when the control qubit is |1> the pair becomes negative
    // (though idk what's the meaning of negative amplitude/phase)
    //
    // the measured qubits is either |00> or |11>
    // just like the previous algorithm (H(c); CNOT(c, t);) without Pauli Z

    let mz = MeasureEachZ(qz);
    let m1 = mz[0];
    let m2 = mz[1];

    ResetAll(qz);

    return (m1, m2);
}

operation SetQubitState(target : Qubit, desired : Result) : Unit {
    if M(target) != desired {
        X(target); // flip state
    }
}
