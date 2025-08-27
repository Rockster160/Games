require "socket"
require "websocket/driver"
require "json"

server = TCPServer.new("0.0.0.0", 4567)
clients = []

def broadcast(clients, button_id:, title:)
  payload = {
    button_id: button_id,
    action: "setTitle",
    payload: { title: title }
  }.to_json

  clients.each do |client|
    client.text(payload)
  end
end

Thread.new do
  loop do
    socket = server.accept
    driver = WebSocket::Driver.server(socket)

    driver.on(:connect) do |_event|
      driver.start
      clients << driver
      puts "[+] Client connected (#{clients.count} total)"
      broadcast(clients, button_id: "download_1", title: "🟢 Connected (#{clients.count})")
    end

    driver.on(:close) do |_|
      clients.delete(driver)
      puts "[-] Client disconnected (#{clients.count} remaining)"
      broadcast(clients, button_id: "download_1", title: "🔴 Disconnected")
    end

    driver.on(:message) do |event|
      puts "[>] Received: #{event.data}"
    end

    Thread.new do
      while !socket.closed? && !socket.eof?
        data = socket.gets
        driver.parse(data) if data
      end
    end
  end
end

Thread.new do
  loop do
    sleep 3
    broadcast(
      clients,
      button_id: "download_1",
      title: "🕒 #{Time.now.strftime("%H:%M:%S")}"
    )
  end
end

puts "✅ WebSocket server running at ws://localhost:4567"
sleep
