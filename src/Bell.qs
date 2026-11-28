import Std.Diagnostics.DumpMachine;

@EntryPoint()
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
