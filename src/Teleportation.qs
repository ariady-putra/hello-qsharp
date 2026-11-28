import Std.Diagnostics.DumpMachine;

operation Main() : Result[] {
    // Allocate the message and receiver qubits
    use message = Qubit();
    use receiver = Qubit();

    // Use the `Teleport` operation to send different quantum states
    let stateInitializerBasisTuples = [
        ("|0>", I, PauliZ),
        ("|1>", X, PauliZ),
        ("|+>", SetToPlus, PauliX),
        ("|->", SetToMinus, PauliX),
    ];

    mutable results = [];
    for (state, init, basis) in stateInitializerBasisTuples {
        // Initialize the message
        init(message);
        Dump($"Teleporting state {state}");

        // Teleport the message
        Teleport(message, receiver);
        Dump($"Received state {state}");

        // Measure bob in the corresponding basis
        let result = Measure([basis], [receiver]);
        results += [result];

        // Reset the qubits to continue teleporting more messages
        Reset(message);
        Reset(receiver);
    }

    return results;
}

operation Entangle(c : Qubit, t : Qubit) : Unit {
    H(c);
    CNOT(c, t);
}

/// Sets a qubit in state |0> to |+>
operation SetToPlus(q : Qubit) : Unit is Adj + Ctl {
    H(q);
}

/// Sets a qubit in state |0> to |->
operation SetToMinus(q : Qubit) : Unit is Adj + Ctl {
    X(q);
    H(q);
}

/// # Summary
/// Sends the state of a message qubit to a receiver qubit by teleportation.
///
/// **NOTE**: After calling `Teleport`, the state of `message` is collapsed.
///
/// # Input
/// ## message: A qubit whose state we wish to send
/// ## to: A qubit initially in the |0> state that we want to send the state of message to
operation Teleport(message : Qubit, to : Qubit) : Unit {
    use from = Qubit(); // allocate the sender's qubit

    Entangle(from, to); // Create some entanglement that we can use to send our message

    CNOT(message, from); // Encode the message into the entangled pair
    // The message qubit is in the unknown state a|0>m+b|1>m
    // so after the sender applies the CNOT gate,
    // the sender's qubits are in a superposition of the four Bell states:
    // |_System> = 0.5|Q+>_MessageSender(a|0>_Receiver+b|1>_Receiver)
    //           + 0.5|Q->_MessageSender(a|0>_Receiver-b|1>_Receiver)
    //           + 0.5|W+>_MessageSender(a|0>_Receiver+b|1>_Receiver)
    //           + 0.5|W->_MessageSender(a|0>_Receiver-b|1>_Receiver)

    H(message); // Transform the Bell states into computational states for measurement

    // Measure the qubits to extract the classical data we need to decode
    // the message by applying the corrections on the receiver's qubit
    // accordingly.
    if M(message) == One { Z(to); }
    if M(from) == One { X(to); }

    Reset(from); // Reset the sender's qubit before releasing
}

function Dump(msg : String) : Unit {
    Message($"{msg}:");
    DumpMachine();
    Message("");
}
