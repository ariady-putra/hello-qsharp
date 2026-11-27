import Std.Convert.ResultArrayAsInt;
import Std.Math.ArcCos;
import Std.Diagnostics.DumpMachine;

@EntryPoint()
operation GenerateRandomNumber() : Int {
    // Multiple-qubit superposition
    use qs = Qubit[3]; // from (0) to (2^3 - 1) = 0-7 // min=0; max=8-1;
    ApplyToEach(H, qs);
    Dump("The qubit register in a uniform superposition");
    //  Basis | Amplitude      | Probability | Phase
    //  -----------------------------------------------
    //  |000⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000
    //  |001⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000
    //  |010⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000
    //  |011⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000
    //  |100⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000
    //  |101⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000
    //  |110⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000
    //  |111⟩ |  0.3536+0.0000𝑖 |    12.5000% |   0.0000

    let bits = MeasureEachZ(qs);
    Dump("Measuring the qubits collapses the superposition to a basis state");
    // anywhere between |000> and |111>

    ResetAll(qs);

    return ResultArrayAsInt(bits);
}

operation GenerateRandomNumberByMeasuringTheQubits1by1() : Int {
    use qs = Qubit[3];
    ApplyToEach(H, qs);

    mutable bits = [];
    for i in 0..Length(qs)-1 {
        Dump($"{i}");

        let q = M(qs[i]);
        Dump($"{q}");

        bits += [q];
        Dump($"{bits}");
    }

    ResetAll(qs);

    return ResultArrayAsInt(bits);
}

operation SkewSuperpositionState() : Result {
    // Suppose you want to create a random bit generator that's skewed,
    // which means that the probability of getting Zero is different from
    // the probability of getting One.
    use q = Qubit();
    // For example, you want the outcome Zero with probability P
    // and the outcome One with probability 1-P
    //
    // Here's a valid qubit state that produces such a random bit generator:
    // |w> = P^0.5 |0> + (1-P)^0.5 |1>
    // For this state |w>, a=P^0.5 and b=(1-P)^0.5 are the probability
    // amplitudes of the basis states |0> and |1>, respectively.
    let p = 1.0 / 3.0; // |0> is 33% and |1> is 67% probability
    // To obtain this state, you can sequentially apply the operator
    // Ry(2 cos^-1 P^0.5) to a qubit that starts in the |0> state.
    //
    // To achieve this result in Q#, use the Ry from the standard library.
    Ry(2.0 * ArcCos(p^0.5), q);
    Dump("The qubit is in the desired state");

    let skewedRandomBit = M(q);
    Reset(q);

    return skewedRandomBit;
}

operation GenerateRandomBit() : Result {
    use q = Qubit();
    Dump("Initialized a qubit");
    //  Basis | Amplitude      | Probability | Phase
    //  -----------------------------------------------
    //    |0⟩ |  1.0000+0.0000𝑖 |   100.0000% |   0.0000

    H(q);
    Dump("Qubit after applying H");
    //  Basis | Amplitude      | Probability | Phase
    //  -----------------------------------------------
    //    |0⟩ |  0.7071+0.0000𝑖 |    50.0000% |   0.0000
    //    |1⟩ |  0.7071+0.0000𝑖 |    50.0000% |   0.0000
    //
    // 0.7071 = 1/(2^0.5)
    // because the qubit is in an equal superposition state,
    // |w> = 1/(2^0.5)|0> + 1/(2^0.5)|1>
    // |w> = 0.7071|0> + 0.7071|1>

    let bit = M(q);
    Dump("Qubit after the measurement");
    //  Basis | Amplitude      | Probability | Phase
    //  -----------------------------------------------
    //    |1⟩ |  1.0000+0.0000𝑖 |   100.0000% |   0.0000
    //
    // OR, |0>

    Reset(q);
    Dump("Qubit after resetting");
    //  Basis | Amplitude      | Probability | Phase
    //  -----------------------------------------------
    //    |0⟩ |  1.0000+0.0000𝑖 |   100.0000% |   0.0000

    return bit;
}

function Dump(msg : String) : Unit {
    Message(msg + ":");
    DumpMachine();
    Message("");
}
