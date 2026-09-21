event dns_request(c: connection, msg: dns_msg,
                  query: string, qtype: count, qclass: count)
    {
    print fmt("dns_request | query=%s | qtype=%d | qclass=%d",
              query, qtype, qclass);
    }

event dns_A_reply(c: connection, msg: dns_msg,
                  ans: dns_answer, a: addr)
    {
    print fmt("dns_A_reply | answer_name=%s | address=%s",
              ans$query, a);
    }
