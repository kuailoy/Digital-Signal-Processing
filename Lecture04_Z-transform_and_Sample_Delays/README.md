# Lecture 04: Z-transform and Sample Delays

## Files

- Z_transform_sample_delays.m
- figures/

## Objective

Study how a finite signal maps to its Z-transform, how a one-sample delay
appears as multiplication by \(z^{-1}\), and how a two-tap FIR system is
described by its transfer function \(H(z)\).

---

## Part 1: A Signal and Its Z-transform

Signal (zero outside these samples): \(x[0]=1,\ x[1]=2,\ x[2]=1\).

#### Questions

1. Identify the sample represented by each term in \(X(z)\).


2. Write the Z-transform of the delayed signal \(x[n-1]\).


3. Explain why delaying the signal by one sample multiplies \(X(z)\) by \(z^{-1}\).


## Part 2: A System with One Sample Delay

System: \(y[n] = 0.5x[n] + 0.5x[n-1]\).

#### Questions

4. Calculate \(y[0], y[1], y[2], y[3]\) by hand. Compare with MATLAB.


5. Explain how \(b = [0.5\ 0.5]\) represents the two terms in \(H(z)\).


## Task 6: Modified System \(H(z) = 0.8 + 0.2z^{-1}\)

#### Questions

6. Change the system to \(H(z) = 0.8 + 0.2z^{-1}\). Which input sample now has
   more influence on the output?


## AI Usage

AI Tool Used:

Prompt:

What AI Suggested:

Did the code work immediately?

What did you modify?

How did you verify the result?
