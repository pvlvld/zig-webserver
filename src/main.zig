const std = @import("std");
pub fn main() !void {
    const sockfd = try std.posix.socket(std.posix.AF.INET, std.posix.SOCK.STREAM, 0);
    if (sockfd < 0) {
        return error.SocketCreationFailed;
    }

    const ip: []const u8 = "127.0.0.1";

    const addr = try std.net.Address.parseIp4(ip, 8080);

    try std.posix.bind(sockfd, &addr.any, addr.getOsSockLen());

    try std.posix.listen(sockfd, 10);

    const response: []const u8 = "HTTP/1.1 200 OK\r\nContent-Length: 13\r\n\r\nHello, World!";

    while (true) {
        const clientfd = try std.posix.accept(sockfd, null, null, 0);
        if (clientfd < 0) {
            continue;
        }

        _ = try std.posix.write(clientfd, response);
        std.posix.close(clientfd);
    }
}
