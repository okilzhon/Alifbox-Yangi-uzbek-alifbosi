#include <jni.h>
#include <stddef.h>
extern size_t alifbox_android_word(const jchar *, size_t, jchar *, size_t);

JNIEXPORT jstring JNICALL Java_uz_alifbox_ime_Engine_convert(JNIEnv *env, jclass cls, jstring word) {
    (void) cls;
    if (!word) return NULL;
    jsize len = (*env)->GetStringLength(env, word);
    if (len < 1 || len > 256) return word;
    jchar input[256], output[512];
    (*env)->GetStringRegion(env, word, 0, len, input);
    if ((*env)->ExceptionCheck(env)) return NULL;
    size_t count = alifbox_android_word(input, len, output, 512);
    return count ? (*env)->NewString(env, output, (jsize)count) : word;
}
