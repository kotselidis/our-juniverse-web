package demo.sun;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

/** How long the GPU needs for a picture. @param picture ms, a running average, with the way there and back @param steps ms of each kernel, as TornadoVM's profiler measured them last @param copied bytes to and from the GPU for one picture @param pictures so far */
record Meter(double picture, Map<String, Double> steps, long copied, long pictures) {

    static final Meter NONE = new Meter(0, Map.of(), 0, 0);

    /** After one more picture. */
    Meter next(long nanos) {
        double ms = nanos / 1e6;
        return new Meter(pictures < 5 ? ms : picture + (ms - picture) * 0.05, steps, copied, pictures + 1);
    }

    /** With the times of a newer measurement. */
    Meter with(Meter read) {
        return new Meter(picture, read.steps.isEmpty() ? steps : read.steps, read.copied == 0 ? copied : read.copied, pictures);
    }

    /** @param log of the profiler, for one picture */
    static Meter read(String log, List<String> names) {
        var each = new LinkedHashMap<String, Double>();
        for (String name : names) {
            var time = Pattern.compile("\\\"[^\\\"]*\\." + name + "\\\"\\s*:\\s*\\{[^}]*?\\\"TASK_KERNEL_TIME\\\"\\s*:\\s*\\\"(\\d+)\\\"").matcher(log);
            while (time.find()) {
                each.put(name, Long.parseLong(time.group(1)) / 1e6);
            }
        }
        long bytes = 0;
        for (String way : List.of("TOTAL_COPY_IN_SIZE_BYTES", "TOTAL_COPY_OUT_SIZE_BYTES")) {
            var size = Pattern.compile("\\\"" + way + "\\\"\\s*:\\s*\\\"(\\d+)\\\"").matcher(log);
            long last = 0;
            while (size.find()) {
                last = Long.parseLong(size.group(1));
            }
            bytes += last;
        }
        return new Meter(0, each, bytes, 0);
    }
}
