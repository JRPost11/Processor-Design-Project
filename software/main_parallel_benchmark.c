#include <stdio.h>
#include <stdint.h>
#include <string.h>


// Single block AES-128 encryption
void aes128_encrypt_block(uint8_t *plaintext, uint8_t *key, uint8_t *ciphertext) {
    __asm__ volatile (
        "lw x24, 0(%0)\n"
        "lw x25, 4(%0)\n"
        "lw x26, 8(%0)\n"
        "lw x27, 12(%0)\n"
        "lw x28, 0(%1)\n"
        "lw x29, 4(%1)\n"
        "lw x30, 8(%1)\n"
        "lw x31, 12(%1)\n"

        "aes32ei\n"
        "aes32em 1\n"
        "aes32em 2\n"
        "aes32em 3\n"
        "aes32em 4\n"
        "aes32em 5\n"
        "aes32em 6\n"
        "aes32em 7\n"
        "aes32em 8\n"
        "aes32em 9\n"
        "aes32ef\n"
        "nop\n"

        "sw x28, 0(%2)\n"
        "sw x29, 4(%2)\n"
        "sw x30, 8(%2)\n"
        "sw x31, 12(%2)\n"
        :
        :   "r"(key), "r"(plaintext), "r"(ciphertext)
        :   "x24", "x25", "x26", "x27", "x28", "x29", "x30", "x31"
    );    
}

// Single block AES-128 encryption
void aes128_decrypt_block(uint8_t *ciphertext, uint8_t *key, uint8_t *plaintext) {
    __asm__ volatile (
        "lw x24, 0(%0)\n"
        "lw x25, 4(%0)\n"
        "lw x26, 8(%0)\n"
        "lw x27, 12(%0)\n"

        "aes32ei\n"
        "aes32em 1\n"
        "aes32em 2\n"
        "aes32em 3\n"
        "aes32em 4\n"
        "aes32em 5\n"
        "aes32em 6\n"
        "aes32em 7\n"
        "aes32em 8\n"
        "aes32em 9\n"

        "lw x28, 0(%1)\n"
        "lw x29, 4(%1)\n"
        "lw x30, 8(%1)\n"
        "lw x31, 12(%1)\n"
        
        "aes32di\n"
        "aes32dm 9\n"
        "aes32dm 8\n"
        "aes32dm 7\n"
        "aes32dm 6\n"
        "aes32dm 5\n"
        "aes32dm 4\n"
        "aes32dm 3\n"
        "aes32dm 2\n"
        "aes32dm 1\n"
        "aes32df\n"
        "nop\n"

        "sw x28, 0(%2)\n"
        "sw x29, 4(%2)\n"
        "sw x30, 8(%2)\n"
        "sw x31, 12(%2)\n"
        :
        :   "r"(key), "r"(ciphertext), "r"(plaintext)
        :   "x24", "x25", "x26", "x27", "x28", "x29", "x30", "x31"
    );    
}

// AES-128 ECB encryption (no padding)
void aes128_ecb_encrypt(uint8_t *plaintext, size_t len, uint8_t *key, uint8_t *ciphertext) {
    if (len % 16 != 0) {
        //printf("Error: Input length must be a multiple of 16 bytes (no padding).\n");
        return;
    }

    for (size_t i = 0; i < len; i += 16) {
        aes128_encrypt_block(&plaintext[i], key, &ciphertext[i]);
    }
}

// AES-128 ECB encryption (no padding)
void aes128_ecb_decrypt(uint8_t *ciphertext, size_t len, uint8_t *key, uint8_t *plaintext) {
    if (len % 16 != 0) {
        //printf("Error: Input length must be a multiple of 16 bytes (no padding).\n");
        return;
    }

    for (size_t i = 0; i < len; i += 16) {
        aes128_decrypt_block(&ciphertext[i], key, &plaintext[i]);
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
    uint8_t ciphertext[16];
    uint8_t plaintext_out[16];
    size_t len = 16; // Single block

    uintptr_t addr;
    uint32_t value;

    aes128_ecb_encrypt(plaintext, len, key, ciphertext);
    aes128_ecb_decrypt(ciphertext, len, key, plaintext_out);
    
    //END OF TEST WRITE (used to identify when the execution of the C code finished): DO NOT REMOVE!
    addr = 0x0100000 + 0x2000; // SRAM base address is 0x0100000.
    value = 0xDEADBEEF;
    write_to_address(addr, value);

    return 0;
}
