#include <stdio.h>
#include <stdint.h>
#include <string.h>


// Round constants for key expansion
static const uint8_t rcon[10] = {
    0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36
};

// Key expansion function
void expand_key(uint32_t *key, uint32_t *round_keys) {
    uint32_t tr;

    for (int i = 0; i < 4; i++) {
        round_keys[i] = key[i];
    }
    
    for (int i = 1; i < 11; i++) {
        round_keys[i * 4] = round_keys[i * 4 - 4] ^ rcon[i - 1];
        tr = (round_keys[i * 4 - 1] >> 8) | (round_keys[i * 4 - 1] << 24);
        
        __asm__ volatile ("aes32esi %0, %1, %2, 0" : "+r" (round_keys[i * 4]) : "r" (round_keys[i * 4]), "r" (tr));
        __asm__ volatile ("aes32esi %0, %1, %2, 1" : "+r" (round_keys[i * 4]) : "r" (round_keys[i * 4]), "r" (tr));
        __asm__ volatile ("aes32esi %0, %1, %2, 2" : "+r" (round_keys[i * 4]) : "r" (round_keys[i * 4]), "r" (tr));
        __asm__ volatile ("aes32esi %0, %1, %2, 3" : "+r" (round_keys[i * 4]) : "r" (round_keys[i * 4]), "r" (tr));
    
        for (int j = 1; j < 4; j++) {
            __asm__ volatile ("xor %0, %1, %2" : "+r" (round_keys[i * 4 + j]) : "r" (round_keys[i * 4 + j - 1]), "r" (round_keys[i * 4 + j - 4]));
        }
    }
}

void inv_mix_columns_key(uint32_t encryption_round_keys[44], uint32_t decryption_round_keys[44]) {
    for (int i = 0; i < 4; i++) {
        decryption_round_keys[i] = encryption_round_keys[i];
    }
    
    for (int i = 4; i < 40; i++) {
        uint32_t tmp = 0;
        __asm__ volatile ("aes32esi %0, %1, %2, 0" : "+r" (tmp) : "r" (tmp), "r" (encryption_round_keys[i]));
        __asm__ volatile ("aes32esi %0, %1, %2, 1" : "+r" (tmp) : "r" (tmp), "r" (encryption_round_keys[i]));
        __asm__ volatile ("aes32esi %0, %1, %2, 2" : "+r" (tmp) : "r" (tmp), "r" (encryption_round_keys[i]));
        __asm__ volatile ("aes32esi %0, %1, %2, 3" : "+r" (tmp) : "r" (tmp), "r" (encryption_round_keys[i]));


        uint32_t tmp2 = 0;
        __asm__ volatile ("aes32dsmi %0, %1, %2, 0" : "+r" (tmp2) : "r" (tmp2), "r" (tmp));
        __asm__ volatile ("aes32dsmi %0, %1, %2, 1" : "+r" (tmp2) : "r" (tmp2), "r" (tmp));
        __asm__ volatile ("aes32dsmi %0, %1, %2, 2" : "+r" (tmp2) : "r" (tmp2), "r" (tmp));
        __asm__ volatile ("aes32dsmi %0, %1, %2, 3" : "+r" (tmp2) : "r" (tmp2), "r" (tmp));

        decryption_round_keys[i] = tmp2;
    }

    for (int i = 40; i < 44; i++) {
        decryption_round_keys[i] = encryption_round_keys[i];
    }
}

// AddRoundKey transformation
void add_round_key(uint32_t *state, uint32_t *round_key) {
    for (int i = 0; i < 4; i++) {
        state[i] ^= round_key[i];
    }

}

// Single block AES-128 encryption
void aes128_encrypt_block(uint8_t *plaintext, uint32_t *round_keys, uint8_t *ciphertext) {
    uint32_t state[4];
    uint32_t a[4];

    memcpy(state, plaintext, 16);

    // Initial AddRoundKey
    add_round_key(state, round_keys);

    // Main rounds (1 to 9)
    for (uint8_t round = 1; round < 10; round++) {
        // Actual round
        for (uint8_t i = 0; i < 4; i++) {
            __asm__ volatile ("aes32esmi %0, %1, %2, 0" : "+r" (a[i]) : "r" (round_keys[round * 4 + i]), "r" (state[i]));
            __asm__ volatile ("aes32esmi %0, %1, %2, 1" : "+r" (a[i]) : "r" (a[i]), "r" (state[(i + 1) & 0x3]));
            __asm__ volatile ("aes32esmi %0, %1, %2, 2" : "+r" (a[i]) : "r" (a[i]), "r" (state[(i + 2) & 0x3]));
            __asm__ volatile ("aes32esmi %0, %1, %2, 3" : "+r" (a[i]) : "r" (a[i]), "r" (state[(i + 3) & 0x3]));
        }
        memcpy(state, a, 16);
    }

    // Final round (10)
    for (int i = 0; i < 4; i++) {
        __asm__ volatile ("aes32esi %0, %1, %2, 0" : "+r" (a[i]) : "r" (round_keys[40 + i]), "r" (state[i]));
        __asm__ volatile ("aes32esi %0, %1, %2, 1" : "+r" (a[i]) : "r" (a[i]), "r" (state[(i + 1) & 0x3]));
        __asm__ volatile ("aes32esi %0, %1, %2, 2" : "+r" (a[i]) : "r" (a[i]), "r" (state[(i + 2) & 0x3]));
        __asm__ volatile ("aes32esi %0, %1, %2, 3" : "+r" (a[i]) : "r" (a[i]), "r" (state[(i + 3) & 0x3]));
    }

    memcpy(ciphertext, a, 16);
}

// void aes128_decrypt_block(uint8_t *ciphertext, uint32_t *round_keys, uint8_t *plaintext) {
void aes128_decrypt_block(uint8_t *ciphertext, uint32_t *round_keys, uint8_t *plaintext) {
    uint32_t state[4];
    uint32_t a[4];

    memcpy(state, ciphertext, 16);

    // Initial AddRoundKey
    add_round_key(state, &round_keys[40]);


    // Main rounds (9 to 1)
    for (int round = 9; round >= 1; round--) {
        for (int i = 0; i < 4; i++) {
            __asm__ volatile ("aes32dsmi %0, %1, %2, 0" : "+r"(a[i]) : "r"(((uint32_t *) &round_keys[round * 4])[i]), "r"(state[(i + 0) & 3]));
            __asm__ volatile ("aes32dsmi %0, %1, %2, 1" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 3) & 3]));
            __asm__ volatile ("aes32dsmi %0, %1, %2, 2" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 2) & 3]));
            __asm__ volatile ("aes32dsmi %0, %1, %2, 3" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 1) & 3]));
        }
        memcpy(state, a, 16);
    }

    // Final Round
    for (int i = 0; i < 4; i++) {
        __asm__ volatile ("aes32dsi %0, %1, %2, 0" : "+r"(a[i]) : "r"(((uint32_t *) &round_keys[0])[i]), "r"(state[(i + 0) & 3]));
        __asm__ volatile ("aes32dsi %0, %1, %2, 1" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 3) & 3]));
        __asm__ volatile ("aes32dsi %0, %1, %2, 2" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 2) & 3]));
        __asm__ volatile ("aes32dsi %0, %1, %2, 3" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 1) & 3]));
    }

    memcpy(plaintext, a, 16);
}

// AES-128 ECB encryption (no padding)
void aes128_ecb_encrypt(uint8_t *plaintext, size_t len, uint8_t *key, uint8_t *ciphertext) {
    if (len % 16 != 0) {
        //printf("Error: Input length must be a multiple of 16 bytes (no padding).\n");
        return;
    }

    uint32_t round_keys[44];
    expand_key((uint32_t *) key, round_keys);

    for (size_t i = 0; i < len; i += 16) {
        aes128_encrypt_block(&plaintext[i], round_keys, &ciphertext[i]);
    }
}

// AES-128 ECB encryption (no padding)
void aes128_ecb_decrypt(uint8_t *ciphertext, size_t len, uint8_t *key, uint8_t *plaintext) {
    if (len % 16 != 0) {
        //printf("Error: Input length must be a multiple of 16 bytes (no padding).\n");
        return;
    }

    uint32_t encryption_round_keys[44];
    uint32_t decryption_round_keys[44];
    expand_key((uint32_t *) key, encryption_round_keys);
    inv_mix_columns_key(encryption_round_keys, decryption_round_keys);

    for (size_t i = 0; i < len; i += 16) {
        aes128_decrypt_block(&ciphertext[i], decryption_round_keys, &plaintext[i]);
    }
}

void write_to_address(uintptr_t addr, uint32_t value) {
    *(volatile uint32_t *)addr = value;
}

void write_v_to_address(uintptr_t addr, uint8_t vector[16]) {
    uint32_t *vector_word = (uint32_t *)vector;
	for(int i = 0; i < 4; i++) {
        write_to_address(addr + i*0x4, vector_word[i]);
    }
}

int main()
{
	// Plaintext: "Hello, World!000" (16 bytes, 1 block)
    uint8_t plaintext[16] = {
        'H', 'e', 'l', 'l', 'o', ',', ' ', 'W',
        'o', 'r', 'l', 'd', '!', '0', '0', '0'
    };
    // Key: "cese4040password" (16 bytes)
    uint8_t key[16] = {
        'c', 'e', 's', 'e', '4', '0', '4', '0',
        'p', 'a', 's', 's', 'w', 'o', 'r', 'd'
    };
    uint8_t expected_output[16] = {0x14, 0x09, 0xA5, 0xFB, 0x1F, 0xF4, 0x4B, 0x71, 0xBE, 0xAA, 0x25, 0x2E, 0x0F, 0x08, 0xF9, 0xAA};
    uint8_t ciphertext[16];
    uint8_t plaintext_out[16];
    size_t len = 16; // Single block

    uintptr_t addr;
    uint32_t value;

    aes128_ecb_encrypt(plaintext, len, key, ciphertext);
    aes128_ecb_decrypt(ciphertext, len, key, plaintext_out);

    addr = 0x0100000 + 0x2000 + 0x30;
    write_v_to_address(addr, expected_output);
    
    addr = 0x0100000 + 0x2000 + 0x40;
    write_v_to_address(addr, ciphertext);

    addr = 0x0100000 + 0x2000 + 0x50;
    write_v_to_address(addr, plaintext_out);

    // Check if calculated and expected match:
    addr = 0x0100000 + 0x2000 + 0x04;  // Some memory-mapped register or memory location
    value = 0xCAFEBABE; //Assume arrays match initially
    for (int i = 0; i < 16; i++) {
        if (plaintext_out[i] != plaintext[i]) {
            value = 0xBAAAAADD; // Set to false value if there's a mismatch
            break;
        }
    }
    for (int i = 0; i < 16; i++) {
        if (ciphertext[i] != expected_output[i]) {
            value = 0xBAAAAADE; // Set to false value if there's a mismatch
            break;
        }
    }
    write_to_address(addr, value);

    //END OF TEST WRITE (used to identify when the execution of the C code finished): DO NOT REMOVE!
    addr = 0x0100000 + 0x2000; // SRAM base address is 0x0100000.
    value = 0xDEADBEEF;
    write_to_address(addr, value);

    return 0;
}
