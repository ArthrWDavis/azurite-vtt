class_name NetworkCodec extends Object

static var join_code: String

## Encode the given IP with the given Password
static func encode(ip: String, password: String) -> String:
	var result: String
	result = ip.to_utf8_buffer().hex_encode()
	return result

## Use the password to decode the join code into an IP
static func decode(code: String, password: String) -> String:
	var result: String
	result = code.hex_decode().get_string_from_utf8()
	return result
