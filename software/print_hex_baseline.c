#include <stdio.h>
#include <stdint.h>
#include <string.h>

void print_hex(const char *label, uint8_t *data, size_t len);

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
    print_hex("Key\t\t", (uint8_t *) &round_keys[40], 16);
    print_hex("Round\t\t", (uint8_t *) state, 16);

    // Main rounds (9 to 1)
    for (int round = 9; round >= 1; round--) {
        for (int i = 0; i < 4; i++) {
            __asm__ volatile ("aes32dsmi %0, %1, %2, 0" : "+r"(a[i]) : "r"(((uint32_t *) &round_keys[round * 4])[i]), "r"(state[(i + 0) & 3]));
            __asm__ volatile ("aes32dsmi %0, %1, %2, 1" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 3) & 3]));
            __asm__ volatile ("aes32dsmi %0, %1, %2, 2" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 2) & 3]));
            __asm__ volatile ("aes32dsmi %0, %1, %2, 3" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 1) & 3]));
        }
        memcpy(state, a, 16);

        print_hex("Key\t\t", (uint8_t *) &round_keys[round * 4], 16);
        print_hex("Round\t\t", (uint8_t *) state, 16);
    }

    // Final Round
    for (int i = 0; i < 4; i++) {
        __asm__ volatile ("aes32dsi %0, %1, %2, 0" : "+r"(a[i]) : "r"(((uint32_t *) &round_keys[0])[i]), "r"(state[(i + 0) & 3]));
        __asm__ volatile ("aes32dsi %0, %1, %2, 1" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 3) & 3]));
        __asm__ volatile ("aes32dsi %0, %1, %2, 2" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 2) & 3]));
        __asm__ volatile ("aes32dsi %0, %1, %2, 3" : "+r"(a[i]) : "r"(a[i]), "r"(state[(i + 1) & 3]));
    }

    print_hex("Key\t\t", (uint8_t *) &round_keys[0], 16);
    print_hex("Round\t\t", (uint8_t *) a, 16);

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

// Helper function to print a byte array in hex
void print_hex(const char *label, uint8_t *data, size_t len) {
    printf("%s: ", label);
    for (size_t i = 0; i < len; i++) {
        printf("%02x ", data[i]);
    }
    printf("\n");
}

// Example usage
int main() {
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
    uint8_t ciphertext[16];
    uint8_t result[16];
    size_t len = 16; // Single block

    aes128_ecb_encrypt(plaintext, len, key, ciphertext);

    print_hex("Plaintext", plaintext, len);
    print_hex("Key", key, 16);
    print_hex("Ciphertext", ciphertext, len);

    aes128_ecb_decrypt(ciphertext, len, key, result);
    print_hex("Result\t\t", result, len);

    return 0;
}
