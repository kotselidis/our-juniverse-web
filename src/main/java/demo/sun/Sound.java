package demo.sun;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;

/** WAV files with 16 bits. */
final class Sound {

    /** @return a file with its head written, and room for the samples @param frames of all channels together at one moment */
    static ByteBuffer wav(int frames, int channels, int rate) {
        int bytes = 2 * frames * channels;
        var file = ByteBuffer.allocate(44 + bytes).order(ByteOrder.LITTLE_ENDIAN);
        file.put("RIFF".getBytes()).putInt(36 + bytes).put("WAVEfmt ".getBytes()).putInt(16).putShort((short) 1).putShort((short) channels);
        return file.putInt(rate).putInt(2 * rate * channels).putShort((short) (2 * channels)).putShort((short) 16).put("data".getBytes()).putInt(bytes);
    }

    private Sound() {
    }
}
