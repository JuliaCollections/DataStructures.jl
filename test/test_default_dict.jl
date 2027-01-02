import DataStructures: DefaultDictBase, OrderedDict

@testset "DefaultDict" begin

    @testset "DefaultDictBase" begin
        #construction
        @test_throws ArgumentError DefaultDictBase()
        @test isa(DefaultDictBase(0.0), DefaultDictBase{Any, Any, Float64, Dict{Any, Any}})
        @test isa(DefaultDictBase(0.0, 1 => 1.0), DefaultDictBase{Int, Float64, Float64, Dict{Int, Float64}})
        @test isa(DefaultDictBase(0.0, [(1, 1.0)]), DefaultDictBase{Int, Float64, Float64, Dict{Int, Float64}})
        #@test isa(DefaultDictBase(0.0, Dict()), DefaultDictBase{Any, Any, Float64, Dict{Any, Any}}))

        ddb = DefaultDictBase{Int, Float64}(0.0)
        @test isa(ddb, DefaultDictBase{Int, Float64, Float64, Dict{Int,Float64}})
        @test isa(DefaultDictBase(1.0, ddb), DefaultDictBase{Int, Float64, Float64, Dict{Int,Float64}})

        @test isa(DefaultDictBase{Int, String}(String), DefaultDictBase{Int, String, typeof(String), Dict{Int, String}})
        @test isa(DefaultDictBase{Int, String}(String; passkey=true), DefaultDictBase{Int, String, typeof(String), Dict{Int, String}})
        @test isa(DefaultDictBase{Int, String}(String; passkey=false), DefaultDictBase{Int, String, typeof(String), Dict{Int, String}})

        e = empty(DefaultDictBase{Int, String}(string; passkey=true))
        @test isa(e, DefaultDictBase{Int, String, typeof(string), Dict{Int, String}})
        @test e[1] == "1"
    end

    @testset "DefaultDict" begin
        @testset "construction" begin
            @test_throws ArgumentError DefaultDict()
            @test_throws ArgumentError DefaultDict(AbstractString, Int)
            @test_throws ArgumentError DefaultDict{AbstractString, Int}()

            @test isa(DefaultDict(0.0, 1 => 1.0), DefaultDict{Int, Float64, Float64})
            @test isa(DefaultDict(0.0, Dict(1 => 1.0)), DefaultDict{Int, Float64, Float64})

            @test isa(DefaultDict{Float64, Int}(0.0), DefaultDict{Float64, Int, Float64})
            @test isa(DefaultDict{Float64, Int}(0.0, Dict()), DefaultDict{Float64, Int, Float64})
            @test isa(DefaultDict{Float64, Int}(0.0, OrderedDict()), DefaultDict{Float64, Int, Float64})
            @test isa(DefaultDict{Float64, Int}(0.0, 1 => 1.0), DefaultDict{Float64, Int, Float64})
            @test isa(DefaultDict{Float64, Int}(0.0, Dict(1 => 1.0)), DefaultDict{Float64, Int, Float64})
            @test isa(DefaultDict{Float64, Int}(0.0, OrderedDict(1 => 1.0)), DefaultDict{Float64, Int, Float64})
        end

        @testset "Core Functionality" begin
            for F in [1, ()->1]
                # empty dictionary
                d = DefaultDict{Char, Int}(F)
                @test length(d) == 0
                @test isempty(d)
                @test d['c'] == 1
                @test setindex!(d, 10, 'd') === d
                @test !isempty(d)
                @test empty!(d) === d
                @test isempty(d)

                # access, modification
                @test (d['a'] += 1) == 2
                @test 'a' in keys(d)
                @test haskey(d, 'a')
                @test get(d, 'b', 0) == 0
                @test !('b' in keys(d))
                @test !haskey(d, 'b')
                @test pop!(d, 'a') == 2
                @test isempty(d)

                # pushing multiple pairs
                @test push!(d, 'c'=>3, 'd'=>4, 'e'=>5, 'f'=>6) === d
                empty!(d)

                # pushing multiple tuples
                @test push!(d, ('c',3), ('d',4), ('e',5), ('f',6)) === d
                empty!(d)

                @test sizehint!(d, 26) === d

                for c in 'a':'z'
                    d[c] = c-'a'+1
                end

                @test d['z'] == 26
                @test d['@'] == 1
                @test length(d) == 27
                @test delete!(d, '@') === d
                @test length(d) == 26

                for (k,v) in d
                    @test v == k-'a'+1
                end

                s = empty(d)
                @test typeof(s) === typeof(d)
                @test s.d.default == d.d.default

                @test sort(collect(keys(d))) == collect('a':'z')
                @test sort(collect(values(d))) == collect(1:26)
            end
        end

        @testset "From Dict" begin
            # Starting from an existing dictionary
            # Note: dictionary is copied upon construction
            e = Dict([('a',1), ('b',3), ('c',5)])
            f = DefaultDict(0, e)
            @test f['d'] == 0
            @test_throws KeyError e['d']
            e['e'] = 9
            @test e['e'] == 9
            @test f['e'] == 0
        end

        @testset "passkey" begin
            calls = 0
            g = DefaultDict{String, Int}(passkey=true) do key
                calls += 1
                return length(key)
            end
            @test g["foobar"] == 6
            @test calls == 1
            @test length(g) == 1
            @test g["baz"] == 3
            @test calls == 2
            @test length(g) == 2
            @test g["foobar"] == 6
            @test calls == 2
            @test length(g) == 2

            @testset "Incorrect Usage" begin
                bad_dds = [
                    DefaultDict{Int, Int}(k -> k, passkey=false),
                    DefaultDict{Int, Int}(() -> 3, passkey=true),
                ]
                for bad_dd in bad_dds
                    bad_dd[3] = 10
                    @test bad_dd[3] == 10
                    @test_throws MethodError bad_dd[234]
                end
            end
        end

        # Alternate constructor
        @test isa(DefaultDict(0.0), DefaultDict{Any, Any, Float64})
        @test isa(DefaultDict(0.0, [(1, 1.0)]), DefaultDict{Int, Float64, Float64})
    end

    @testset "DefaultOrderedDict" begin
        @testset "construction" begin
            @test_throws ArgumentError DefaultOrderedDict()
            @test_throws ArgumentError DefaultOrderedDict(AbstractString, Int)
            @test_throws ArgumentError DefaultOrderedDict{AbstractString, Int}()

            @test isa(DefaultOrderedDict(0.0, 1 => 1.0), DefaultOrderedDict{Int, Float64, Float64})
            @test isa(DefaultOrderedDict(0.0, Dict(1 => 1.0)), DefaultOrderedDict{Int, Float64, Float64})

            @test isa(DefaultOrderedDict{Float64, Int}(0.0), DefaultOrderedDict{Float64, Int, Float64})
            @test isa(DefaultOrderedDict{Float64, Int}(0.0, Dict()), DefaultOrderedDict{Float64, Int, Float64})
            @test isa(DefaultOrderedDict{Float64, Int}(0.0, OrderedDict()), DefaultOrderedDict{Float64, Int, Float64})
            @test isa(DefaultOrderedDict{Float64, Int}(0.0, 1 => 1.0), DefaultOrderedDict{Float64, Int, Float64})
            @test isa(DefaultOrderedDict{Float64, Int}(0.0, Dict(1 => 1.0)), DefaultOrderedDict{Float64, Int, Float64})
            @test isa(DefaultOrderedDict{Float64, Int}(0.0, OrderedDict(1 => 1.0)), DefaultOrderedDict{Float64, Int, Float64})
        end

        @testset "Core Functionality" begin
            for F in [1, ()->1]
                # empty dictionary
                d = DefaultOrderedDict{Char, Int}(F)
                @test length(d) == 0
                @test isempty(d)
                @test d['c'] == 1
                @test setindex!(d, 10, 'd') === d
                @test !isempty(d)
                @test empty!(d) === d
                @test isempty(d)

                # access, modification
                @test (d['a'] += 1) == 2
                @test 'a' in keys(d)
                @test haskey(d, 'a')
                @test get(d, 'b', 0) == 0
                @test !('b' in keys(d))
                @test !haskey(d, 'b')
                @test pop!(d, 'a') == 2
                @test isempty(d)

                # pushing multiple pairs
                @test push!(d, 'c'=>3, 'd'=>4, 'e'=>5, 'f'=>6) === d
                empty!(d)

                # pushing multiple tuples
                @test push!(d, ('c',3), ('d',4), ('e',5), ('f',6)) === d
                empty!(d)

                @test sizehint!(d, 26) === d

                for c in 'a':'z'
                    d[c] = c-'a'+1
                end

                @test d['z'] == 26
                @test d['@'] == 1
                @test length(d) == 27
                @test delete!(d, '@') === d
                @test length(d) == 26

                for (k,v) in d
                    @test v == k-'a'+1
                end

                @test collect(keys(d)) == collect('a':'z')
                @test collect(values(d)) == collect(1:26)

                s = empty(d)
                @test typeof(s) === typeof(d)
                @test s.d.default == d.d.default
            end
        end

        @testset "Alternate constructor" begin
            @test isa(DefaultOrderedDict(0.0), DefaultOrderedDict{Any, Any, Float64})
            @test isa(DefaultOrderedDict(0.0, [(1, 1.0)]), DefaultOrderedDict{Int, Float64, Float64})
        end

        @testset "merge preserves order (issue #758)" begin
            d = DefaultOrderedDict(0, "z" => 1, "c" => 2, "b" => 3)
            d2 = DefaultOrderedDict(0, "f" => 4, "c" => 5)
            merged = merge(d, d2)
            @test merged isa OrderedDict{String,Int}
            @test collect(merged) == ["z" => 1, "c" => 5, "b" => 3, "f" => 4]
            @test collect(d) == ["z" => 1, "c" => 2, "b" => 3]
            @test collect(d2) == ["f" => 4, "c" => 5]

            # Mixed dictionary types and value promotion, in the order visited.
            d3 = OrderedDict("c" => 1.5, "q" => 2.5)
            mixed = merge(d, d2, d3)
            @test mixed isa OrderedDict{String,Float64}
            @test collect(mixed) == ["z" => 1.0, "c" => 1.5, "b" => 3.0, "f" => 4.0, "q" => 2.5]

            # A single argument still returns an independent, plain dictionary.
            single = merge(d)
            @test single isa OrderedDict{String,Int}
            @test collect(single) == collect(d)
            single["z"] = 9
            @test d["z"] == 1

            empty_d = DefaultOrderedDict{String,Int}(0)
            @test merge(empty_d) isa OrderedDict{String,Int}
            @test isempty(merge(empty_d))
            @test collect(merge(empty_d, d)) == collect(d)
            unordered = merge(DefaultDict(0, d), d2)
            @test unordered isa Dict{String,Int}
            @test unordered == merged

            # A merge visits stored pairs, without invoking a default factory.
            factory_d = DefaultOrderedDict(k -> error("unexpected default"), "x" => 1; passkey=true)
            @test collect(merge(factory_d, d2)) == ["x" => 1, "f" => 4, "c" => 5]
            @test_throws KeyError merge(factory_d)["missing"]
        end

        @testset "issue #216" begin
            @test DataStructures.isordered(DefaultOrderedDict{Int, String})
        end

    end

end
