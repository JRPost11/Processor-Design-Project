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
    for ( int i = 0; i < 16; i ++) {
        if (plaintext_out[i] != plaintext[i]) {
            value = 0xBAAAAADD ; // Set to false value if there ’s a mismatch
            break ;
        }
    }
    for (int i = 0; i < 16; i++) {
        if (ciphertext[i] != expected_output[i]) {
            value = 0xBAAAAADE; // Set to false value if there's a mismatch
            break;
        }
    }
    // The last letter in case of a fail will tell whether encryption or decryption failed
    write_to_address(addr, value);

    //END OF TEST WRITE (used to identify when the execution of the C code finished): DO NOT REMOVE!
    addr = 0x0100000 + 0x2000; // SRAM base address is 0x0100000.
    value = 0xDEADBEEF;
    write_to_address(addr, value);

    return 0;
}
