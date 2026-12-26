# Baochip Log of Errata Postings: BLEP

A Baochip Log of Errata Postings (BLEP) is a silicon errata notice by Baochip. It documents known problems in the chip. These problems often carry security-relevant consequences, and so the postings in this directory should be considered in-scope for any security review.

Each posting consists of a human-generated summary, along with an optional AI-generated appendix.

## General Notice to Secure Application Developers

1. It is always recommended to use standard Rust cryptography libraries, especially for public key primitives.
2. The Xous operating system is the focus for hardened hardware driver implementations. Third party reference libraries are out of scope for review. Using LLMs to translate C drivers into Rust does not make them side-channel safe.
3. The SCE hardware cryptography primitives should be used with extreme caution, as several BLEPs have been issued regarding the block. We expect several more to come. Hence, recommendation (1) - when possible, use the standard, better-reviewed software-based cryptography primitives.
4. The Xous operating system conservatively introduces hardware performance accelerations on select cryptographic primitives. If a particular cryptographic primitive that you require has yet to be optimized, please open an issue on the `xous-core` repo.
5. If you would really like to DIY some performant cryptographic primitives, consider using the BIO as an arithmetic accelerator.